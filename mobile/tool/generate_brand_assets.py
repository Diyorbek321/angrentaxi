#!/usr/bin/env python3
"""Brend belgisi (sariq fon, qora "AT" + 2 qatorli shashka) — BITTA manbadan:

  * iOS ilova ikonkasi        ios/Runner/Assets.xcassets/AppIcon.appiconset
  * Android ikonkalari        android/app/src/main/res/mipmap-*/ic_launcher.png
  * iOS kirish ekrani belgisi LaunchImage.imageset (160pt, shaffof)
  * Android kirish belgisi    drawable-*/launch_logo.png (160dp, shaffof)
  * Flutter BootSplash        assets/images/brand_mark.png
  * HAYDOVCHI ikonkasi        AppIcon-Driver.appiconset + android/app/src/driver
                              (teskari: qora fon, sariq belgi — telefonda
                              yo'lovchi ilovasidan darhol ajraladi)

Native kirish ekrani va Flutter'ning BrandSplash'i bir xil rasmni bir xil
o'lchamda chizadi — o'tish sezilmaydi. Rang o'zgarsa: Y/INK ni app_theme.dart
dagi kCta/kInk bilan moslang va qayta ishga tushiring:
    python3 tool/generate_brand_assets.py
"""
from PIL import Image, ImageDraw, ImageFont
import os
import pathlib
R=str(pathlib.Path(__file__).resolve().parent.parent)
FONT=R+'/assets/google_fonts/PlusJakartaSans-ExtraBold.ttf'
Y=(245,197,24); INK=(23,24,26)

def draw_mark(d, S, ox=0, oy=0, ink=INK):
    """AT + 2 qatorli shashka; S — kvadrat tomoni."""
    f=ImageFont.truetype(FONT,int(S*0.42))
    # harflarni alohida, biroz zichroq
    letters=['A','T']; ws=[]
    for L in letters:
        bb=d.textbbox((0,0),L,font=f); ws.append((bb, bb[2]-bb[0]))
    gap=-S*0.005
    total=sum(w for _,w in ws)+gap
    h=max(bb[3]-bb[1] for bb,_ in ws)
    x=ox+(S-total)/2; cy=oy+S*0.42
    for (bb,w),L in zip(ws,letters):
        d.text((x-bb[0], cy-h/2-bb[1]),L,font=f,fill=ink); x+=w+gap
    n=8; bw=S*0.58; cell=bw/n; x0=ox+(S-bw)/2; y0=oy+S*0.665
    for r in range(2):
        for c in range(n):
            if (r+c)%2==0:
                d.rectangle([x0+c*cell, y0+r*cell, x0+(c+1)*cell-1, y0+(r+1)*cell-1], fill=ink)

def icon(S):
    im=Image.new('RGB',(S,S),Y); draw_mark(ImageDraw.Draw(im),S); return im

def driver_icon(S):
    im=Image.new('RGB',(S,S),INK); draw_mark(ImageDraw.Draw(im),S,ink=Y); return im

def logo(S):
    im=Image.new('RGBA',(S,S),(0,0,0,0)); draw_mark(ImageDraw.Draw(im),S); return im

# iOS ikonka (RGB, alfasiz)
icon(1024).save(R+'/ios/Runner/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png')
# Android ikonkalar
for dpi,s in [('mdpi',48),('hdpi',72),('xhdpi',96),('xxhdpi',144),('xxxhdpi',192)]:
    big=icon(1024).resize((s,s),Image.LANCZOS)
    big.save(f'{R}/android/app/src/main/res/mipmap-{dpi}/ic_launcher.png')
# iOS launch logo: 160pt
L=R+'/ios/Runner/Assets.xcassets/LaunchImage.imageset/'
for n,s in [('LaunchImage.png',160),('LaunchImage@2x.png',320),('LaunchImage@3x.png',480)]:
    logo(s*4).resize((s,s),Image.LANCZOS).save(L+n)
# Android launch logo (160dp)
for dpi,k in [('mdpi',1),('hdpi',1.5),('xhdpi',2),('xxhdpi',3),('xxxhdpi',4)]:
    s=int(160*k); p=f'{R}/android/app/src/main/res/drawable-{dpi}'
    os.makedirs(p,exist_ok=True)
    logo(s*4).resize((s,s),Image.LANCZOS).save(p+'/launch_logo.png')
# Flutter asset (boot splash bilan bir xil rasm — sakrash bo'lmasin)
logo(1920).resize((480,480),Image.LANCZOS).save(R+'/assets/images/brand_mark.png')
# Haydovchi ikonkalari
D=R+'/ios/Runner/Assets.xcassets/AppIcon-Driver.appiconset'
os.makedirs(D,exist_ok=True)
driver_icon(1024).save(D+'/AppIcon-1024.png')
with open(D+'/Contents.json','w') as fh:
    fh.write('{\n  "images" : [\n    {\n      "filename" : "AppIcon-1024.png",\n      "idiom" : "universal",\n      "platform" : "ios",\n      "size" : "1024x1024"\n    }\n  ],\n  "info" : {\n    "author" : "xcode",\n    "version" : 1\n  }\n}\n')
for dpi,s in [('mdpi',48),('hdpi',72),('xhdpi',96),('xxhdpi',144),('xxxhdpi',192)]:
    p=f'{R}/android/app/src/driver/res/mipmap-{dpi}'
    os.makedirs(p,exist_ok=True)
    driver_icon(1024).resize((s,s),Image.LANCZOS).save(p+'/ic_launcher.png')
print('ok')
