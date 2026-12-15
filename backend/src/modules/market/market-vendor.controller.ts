import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Patch,
  Post,
  Put,
  Query,
  UploadedFile,
  UseGuards,
  UseInterceptors,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { ApiBearerAuth, ApiConsumes, ApiOperation, ApiTags } from '@nestjs/swagger';
import { MarketService } from './market.service';
import { MarketImagesService } from './market-images.service';
import { CatalogImageService } from '../storage/catalog-image.service';
import { catalogImageMulterOptions, requireImage } from '../storage/catalog-images';
import type { UploadedMemoryFile } from '../drivers/driver-uploads';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { RolesGuard } from '../auth/roles.guard';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { Roles } from '../../common/decorators/roles.decorator';
import { User, UserRole } from '../../database/entities/user.entity';
import { ParseUUIDPipe } from '../../common/pipes/parse-uuid.pipe';
import { VendorCashService } from '../delivery/vendor-cash.service';
import { CashReceivedDto } from '../delivery/dto/cash-received.dto';
import { OptionalEnumPipe } from '../../common/pipes/optional-enum.pipe';
import { UpdateStoreDto } from './dto/update-store.dto';
import { CreateCategoryDto, UpdateCategoryDto } from './dto/category.dto';
import { CreateProductDto, UpdateProductDto } from './dto/product.dto';
import { BulkUpdateProductsDto } from './dto/bulk-update-products.dto';
import { VendorProductQueryDto } from './dto/vendor-product-query.dto';
import { MarketOrderStatus } from '../../database/entities/market-order.entity';

@ApiTags('Market (vendor)')
@ApiBearerAuth('JWT-auth')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(UserRole.MARKET)
@Controller('market/vendor')
export class MarketVendorController {
  constructor(
    private readonly marketService: MarketService,
    private readonly marketImages: MarketImagesService,
    private readonly catalogImages: CatalogImageService,
    private readonly vendorCash: VendorCashService,
  ) {}

  @Get('store')
  @ApiOperation({ summary: 'Get my store profile' })
  getStore(@CurrentUser() user: User) {
    return this.marketService.getStoreByOwner(user.id);
  }

  @Patch('store')
  @ApiOperation({ summary: 'Update my store settings' })
  async updateStore(@CurrentUser() user: User, @Body() dto: UpdateStoreDto) {
    return this.marketService.updateStore(user.id, dto);
  }

  @Put('store/image')
  @ApiConsumes('multipart/form-data')
  @ApiOperation({ summary: "Do'kon muqovasini yuklash/almashtirish" })
  @UseInterceptors(FileInterceptor('image', catalogImageMulterOptions))
  async uploadStoreImage(@CurrentUser() user: User, @UploadedFile() file: UploadedMemoryFile) {
    const store = await this.marketService.getStoreByOwner(user.id);
    return this.marketImages.setStoreImage(store.id, requireImage(file));
  }

  @Delete('store/image')
  @ApiOperation({ summary: "Do'kon muqovasini olib tashlash" })
  async removeStoreImage(@CurrentUser() user: User) {
    const store = await this.marketService.getStoreByOwner(user.id);
    return this.marketImages.setStoreImage(store.id, null);
  }

  @Get('dashboard')
  @ApiOperation({ summary: "Vendor dashboard summary" })
  async getDashboard(@CurrentUser() user: User) {
    const store = await this.marketService.getStoreByOwner(user.id);
    return this.marketService.getDashboard(store.id);
  }

  @Get('reports')
  @ApiOperation({ summary: 'Vendor sales reports' })
  async getReports(@CurrentUser() user: User) {
    const store = await this.marketService.getStoreByOwner(user.id);
    return this.marketService.getReports(store.id);
  }

  // ---------- categories ----------

  @Get('categories')
  @ApiOperation({ summary: 'List my categories' })
  async listCategories(@CurrentUser() user: User) {
    const store = await this.marketService.getStoreByOwner(user.id);
    return this.marketService.listCategoriesWithCounts(store.id);
  }

  @Post('categories')
  @ApiOperation({ summary: 'Create a category' })
  async createCategory(@CurrentUser() user: User, @Body() dto: CreateCategoryDto) {
    const store = await this.marketService.getStoreByOwner(user.id);
    return this.marketService.createCategory(store.id, dto);
  }

  @Patch('categories/:id')
  @ApiOperation({ summary: 'Update a category' })
  async updateCategory(
    @CurrentUser() user: User,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: UpdateCategoryDto,
  ) {
    const store = await this.marketService.getStoreByOwner(user.id);
    return this.marketService.updateCategory(store.id, id, dto);
  }

  @Delete('categories/:id')
  @ApiOperation({ summary: 'Delete a category' })
  async deleteCategory(@CurrentUser() user: User, @Param('id', ParseUUIDPipe) id: string) {
    const store = await this.marketService.getStoreByOwner(user.id);
    await this.marketService.deleteCategory(store.id, id);
    return { deleted: true };
  }

  // ---------- products ----------

  @Get('products')
  @ApiOperation({ summary: 'List my products' })
  async listProducts(@CurrentUser() user: User) {
    const store = await this.marketService.getStoreByOwner(user.id);
    return this.marketService.listProducts(store.id);
  }

  @Get('products/browse')
  @ApiOperation({ summary: 'List my products — paged, with search and status/category filters' })
  async browseProducts(@CurrentUser() user: User, @Query() query: VendorProductQueryDto) {
    const store = await this.marketService.getStoreByOwner(user.id);
    return this.marketService.browseProducts(store.id, query);
  }

  @Post('products')
  @ApiOperation({ summary: 'Create a product' })
  async createProduct(@CurrentUser() user: User, @Body() dto: CreateProductDto) {
    const store = await this.marketService.getStoreByOwner(user.id);
    return this.marketService.createProduct(store.id, dto);
  }

  @Patch('products/bulk-status')
  @ApiOperation({ summary: 'Bulk activate/hide products' })
  async bulkUpdateProducts(@CurrentUser() user: User, @Body() dto: BulkUpdateProductsDto) {
    const store = await this.marketService.getStoreByOwner(user.id);
    return this.marketService.bulkUpdateProductStatus(store.id, dto);
  }

  @Patch('products/:id')
  @ApiOperation({ summary: 'Update a product (price, stock, status, etc.)' })
  async updateProduct(
    @CurrentUser() user: User,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: UpdateProductDto,
  ) {
    const store = await this.marketService.getStoreByOwner(user.id);
    return this.marketService.updateProduct(store.id, id, dto);
  }

  @Delete('products/:id')
  @ApiOperation({
    summary: "Mahsulotni o'chirish — sotilgan/zaxira tarixi bo'lsa yashiriladi ({ deleted: false, hidden: true })",
  })
  async deleteProduct(@CurrentUser() user: User, @Param('id', ParseUUIDPipe) id: string) {
    const store = await this.marketService.getStoreByOwner(user.id);
    const { deleted, hidden, imageKey } = await this.marketService.deleteProduct(store.id, id);
    await this.catalogImages.discard(imageKey);
    return { deleted, hidden };
  }

  @Put('products/:id/image')
  @ApiConsumes('multipart/form-data')
  @ApiOperation({ summary: 'Mahsulot rasmini yuklash/almashtirish' })
  @UseInterceptors(FileInterceptor('image', catalogImageMulterOptions))
  async uploadProductImage(
    @CurrentUser() user: User,
    @Param('id', ParseUUIDPipe) id: string,
    @UploadedFile() file: UploadedMemoryFile,
  ) {
    const store = await this.marketService.getStoreByOwner(user.id);
    return this.marketImages.setProductImage(store.id, id, requireImage(file));
  }

  @Delete('products/:id/image')
  @ApiOperation({ summary: 'Mahsulot rasmini olib tashlash' })
  async removeProductImage(@CurrentUser() user: User, @Param('id', ParseUUIDPipe) id: string) {
    const store = await this.marketService.getStoreByOwner(user.id);
    return this.marketImages.setProductImage(store.id, id, null);
  }

  @Get('stock/summary')
  @ApiOperation({ summary: 'Out-of-stock / low-stock counts and the restock list' })
  async stockSummary(@CurrentUser() user: User) {
    const store = await this.marketService.getStoreByOwner(user.id);
    return this.marketService.stockSummary(store);
  }

  @Get('stock/movements')
  @ApiOperation({ summary: 'Recent stock movements' })
  async listStockMovements(@CurrentUser() user: User) {
    const store = await this.marketService.getStoreByOwner(user.id);
    return this.marketService.listStockMovements(store.id);
  }

  // ---------- orders ----------

  @Get('orders')
  @ApiOperation({ summary: 'List orders for my store' })
  async listOrders(
    @CurrentUser() user: User,
    @Query('status', new OptionalEnumPipe(MarketOrderStatus, 'status'))
    status?: MarketOrderStatus,
  ) {
    const store = await this.marketService.getStoreByOwner(user.id);
    return this.marketService.listOrders(store.id, status);
  }

  @Get('orders/:id')
  @ApiOperation({ summary: 'Get order detail' })
  async getOrder(@CurrentUser() user: User, @Param('id', ParseUUIDPipe) id: string) {
    const store = await this.marketService.getStoreByOwner(user.id);
    return this.marketService.getOrder(store.id, id);
  }

  @Patch('orders/:id/items/:index/toggle-pack')
  @ApiOperation({ summary: 'Toggle packed state of an order item' })
  async togglePack(
    @CurrentUser() user: User,
    @Param('id', ParseUUIDPipe) id: string,
    @Param('index') index: string,
  ) {
    const store = await this.marketService.getStoreByOwner(user.id);
    return this.marketService.togglePackItem(store.id, id, Number(index));
  }

  @Patch('orders/:id/advance')
  @ApiOperation({ summary: 'Advance order to the next status' })
  async advanceOrder(@CurrentUser() user: User, @Param('id', ParseUUIDPipe) id: string) {
    const store = await this.marketService.getStoreByOwner(user.id);
    return this.marketService.advanceOrder(store.id, id);
  }

  @Post('orders/:id/redispatch')
  @ApiOperation({ summary: 'Send a new courier after the previous one was not found or cancelled' })
  async redispatchOrder(@CurrentUser() user: User, @Param('id', ParseUUIDPipe) id: string) {
    const store = await this.marketService.getStoreByOwner(user.id);
    return this.marketService.redispatchDelivery(store.id, id);
  }

  @Post('orders/:id/confirm-returned')
  @ApiOperation({ summary: "Qaytarilgan buyurtma do'konga qaytib keldi (INCIDENT-POLICY §2)" })
  async confirmReturned(@CurrentUser() user: User, @Param('id', ParseUUIDPipe) id: string) {
    const store = await this.marketService.getStoreByOwner(user.id);
    return this.marketService.confirmReturned(store.id, id);
  }

  /**
   * Naqd buyurtma: kuryer tovar pulini to'ladimi (`delivery/vendor-cash.ts`).
   * "Olmadim" — dispetcherga nizo ketadi.
   */
  @Patch('orders/:id/cash-received')
  @ApiOperation({ summary: "Kuryerdan tovar puli olindi / olinmadi (naqd buyurtma)" })
  async cashReceived(
    @CurrentUser() user: User,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: CashReceivedDto,
  ) {
    await this.vendorCash.vendorDecision(user.id, 'market', id, dto.received);
    return { ok: true };
  }
}
