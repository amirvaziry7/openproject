# ۰۸ ـ ساخت و انتقال ایمیج Docker

## Quick-add type localization `.21` (2026-12-01)

Release: `ghcr.io/amirvaziry7/openproject:18.0.0-fa.21-quick-add-locales`
Image ID: `sha256:e194906830b099d76f6d8c38f9b6ccb3ae41a554fa92f6cbb10035f1b63efd15`

This patch layers only
`lib/redmine/menu_manager/top_menu/quick_add_menu.rb` on the verified production
`.20` image, whose ID is `sha256:40f179838100e7593804a54dff5e86120aa7b3344ab8768e221c6c2149c71b51`.
Existing seed translations supply the captions; no frontend asset build,
translation regeneration, migrations or seed execution is needed. The context
and source/archive SHA256 manifest are retained privately on the server:

```sh
cd /opt/apps/openproject/rollout-fa-20261201-1rkgojuj
docker build --pull=false --network=none \
  -t ghcr.io/amirvaziry7/openproject:18.0.0-fa.21-quick-add-locales \
  candidate-context
```

```dockerfile
FROM ghcr.io/amirvaziry7/openproject:18.0.0-fa.20-language-login
ADD --chown=app:app runtime-source.tar.gz /app/
LABEL org.opencontainers.image.description="Localized standard work package types in quick add menu"
```

The runtime source checksum was verified inside the image. An isolated restored
database probe checked six enabled type captions in both languages, unique
accessible IDs, original creation routes and unchanged stored type names/colors.
The image was built on the production engine without a registry push.


## Persian login/welcome patch image `.20` (2026-12-01)

This patch changes three Ruby/ERB runtime files and reuses the already compiled
frontend from the verified production `.19` image. It has no new migrations or
Node dependencies. The release tag is local to the production Docker engine;
no registry push was performed:

```text
ghcr.io/amirvaziry7/openproject:18.0.0-fa.20-language-login
sha256:40f179838100e7593804a54dff5e86120aa7b3344ab8768e221c6c2149c71b51
```

The reproducible build context is retained in the private rollout directory as
`candidate-context.tar` and `candidate-context/`; its manifest contains SHA256
for each patched source file and the archive. The base is exactly production
`.19`, ID `sha256:b9798de9389aac564222469188c118b8b52a407132e6f7d7493fb04396b84a99`.
The manifest records that this is a working tree patch on top of Git HEAD,
without claiming uncommitted changes belong to that commit.

```sh
cd /opt/apps/openproject/rollout-fa-20261201-hntkjyxb
docker build --pull=false --network=none \
  -t ghcr.io/amirvaziry7/openproject:18.0.0-fa.20-language-login \
  candidate-context
```

Dockerfile in that context:

```dockerfile
FROM ghcr.io/amirvaziry7/openproject:18.0.0-fa.19-ec4911ab732
ADD --chown=app:app runtime-source.tar.gz /app/
LABEL org.opencontainers.image.description="Persian login preference and localized seeded welcome"
```

The archive contains only `app/controllers/application_controller.rb`,
`app/components/homescreen/blocks/welcome.rb` and its `welcome.html.erb` template,
with normalized LF source and app ownership. Source checksums were verified
inside the resulting image before its isolated database probe.


[فهرست مستندات](README.md)

## ساخت release جدید برای سرور — ۲۰۲۶-۱۲-۰۱

ایمیج مستقرشدهٔ فعلی `ghcr.io/amirvaziry7/openproject:18.0.0-fa.19-ec4911ab732` روی سرور با شناسهٔ `sha256:b9798de9389aac564222469188c118b8b52a407132e6f7d7493fb04396b84a99` ساخته شد. نسخهٔ Ruby برابر 4.0.7 و Bundler برابر 4.0.21 از runtime قبلیِ تأییدشدهٔ `.18` حفظ شد. وابستگی‌ها و migrationها نسبت به همان baseline تفاوت نداشتند.

ساخت کامل قبلی از Dockerfile اصلی به خطای دسترسی ۴۰۳ به Docker Hub رسیده بود. برای این release از همان runtime موجود استفاده شد: ۵۲ فایل اجرایی تغییرکرده با commit هدف تطبیق داده شدند، assetهای کامپایل‌شدهٔ آخرین ساخت محلیِ آزمایش‌شده استفاده شدند و manifest فرانت‌اند روی سرور بازسازی شد. این روش، ساخت کامل دوبارهٔ Ruby و Node و وابستگی‌ها نیست. شناسهٔ image محلیِ preview با شناسهٔ release ساخته‌شده روی سرور یکسان نیست؛ برای استقرار و گزارش به شناسهٔ سرور مراجعه کنید.

بستهٔ ساخت ۳۵٬۴۳۰٬۴۰۰ بایتی، پس از قطع انتقال کامل SSH، با قابلیت ادامهٔ انتقال ارسال و SHA256 آن قبل از استخراج تأیید شد. بسته فقط Dockerfile، آرشیو کد تغییرکرده و آرشیو assetهای فرانت‌اند را داشت؛ فایل‌های محیطی و اطلاعات دیتابیس در آن نبودند. ساخت از image پایهٔ موجود با ID تأییدشده و بدون شبکه برای مرحله‌های build انجام شد:

```sh
docker build --pull=false --network=none \
  -t ghcr.io/amirvaziry7/openproject:18.0.0-fa.19-ec4911ab732 \
  /opt/apps/openproject/rollout-fa-20261201-f6vcszpc/candidate-context
```

image قبل از استقرار روی دیتابیس مستقل `openproject_verify_20261201_f6vcszpc` و پیوست‌های کپی‌شده اجرا شد. صفر migration معلق، خواندن داده‌ها، ریال بدون تغییر مقدار نرخ‌ها، ترجمه‌های دو زبان و پنهان بودن تبلیغات تأیید شد. tag با قالب GHCR تنها نام image است؛ registry push انجام نشد و نسخهٔ فعال روی Docker همین سرور موجود است.

## فرایند پشتیبانی‌شده

ایمیج کامل از [Dockerfile تولید](../docker/prod/Dockerfile) و target `slim` ساخته شد. build، gemها و وابستگی‌های frontend را نصب، pluginها را ثبت، ترجمه‌ها را export و assetهای Production را compile می‌کند. دیتابیس build از نوع `nulldb` است؛ ساخت ایمیج به اطلاعات Production نیاز ندارد.

| ابزار | نسخه/شرط در build ثبت‌شده |
| --- | --- |
| Ruby | `4.0.7`؛ مطابق `.ruby-version` |
| Bundler | `4.0.21`؛ مطابق lockfile و pin اصلاح‌شدهٔ Dockerfile |
| Node.js | شرط پروژه `^24.15.0`؛ Docker build ثبت‌شده `24.19.0` |
| npm | سری `11.x`؛ Docker build ثبت‌شده `11.19.0` |
| پلتفرم | `linux/amd64` |

این‌ها نسخه‌های ثبت‌شده در فرایندند؛ پیش از build آینده، فایل‌های همان revision و نسخهٔ واقعی محیط را بررسی کنید. Ruby/Bundler اولیهٔ میزبان Windows با نیاز پروژه هماهنگ نبود؛ اجرای موفق backend داخل Docker انجام شد.

## علت ابزار آماده‌سازی Windows

build مستقیم اولیه به علت shebang با پایان خط CRLF نتوانست اسکریپت Linux را اجرا کند. [prepare_docker_context.py](../script/i18n/prepare_docker_context.py) یک archive کنترل‌شده می‌سازد:

- فایل‌های tracked را با محتوای فعلی checkout می‌خواند.
- executable mode ثبت‌شده در Git و symlink را لحاظ می‌کند.
- متن UTF-8 را فقط داخل archive از CRLF به LF تبدیل می‌کند.
- بایت فایل باینری را تغییر نمی‌دهد.
- مسیرهای جدید مشخص در `EXTRA_PATHS` را اضافه می‌کند.
- manifest با SHA256 هر ورودی تولید می‌کند.

فایل جدیدی که نه tracked باشد و نه در `EXTRA_PATHS`، الزاماً وارد build نمی‌شود. فایل خصوصی را برای حل این مسئله stage نکنید. از این ابزار به‌صورت هم‌زمان روی یک `tmp/persian-build` استفاده نکنید.

## دستور ساخت روی Windows

از ریشهٔ مخزن، برای نسخهٔ جدید یک tag تازه انتخاب کنید؛ tag منتشر/نصب‌شدهٔ موجود را بازنویسی نکنید:

```powershell
git status --short
ruby --version
bundle --version
node --version
npm --version
docker version

$candidateImage = 'ghcr.io/amirvaziry7/openproject:18.0.0-fa.YYYYMMDD-REVISION'
python script/i18n/prepare_docker_context.py --build --tag $candidateImage
docker image inspect $candidateImage
docker run --rm --network none $candidateImage ruby script/i18n/check_persian
```

`YYYYMMDD-REVISION` نمونه است؛ پیش از اجرا با شناسهٔ واقعی نسخه جایگزین شود. خروجی‌ها در `tmp/persian-build/source.tar`، `source-manifest.json` و `build.log` قرار می‌گیرند.

### انتخاب snapshot

| حالت | رفتار |
| --- | --- |
| بدون گزینهٔ reuse/refresh | snapshot تازه از فایل‌های Git و مسیرهای صریح |
| `--refresh --build` | به‌روزرسانی snapshot قبلی از diff نسبت به HEAD و مسیرهای صریح |
| `--reuse --build` | ساخت عمدی همان snapshot قبلی |

پس از تغییر HEAD، `--refresh` الزاماً همهٔ تفاوت‌های snapshot قدیمی با commit تازه را پیدا نمی‌کند. برای release جدید یا شک دربارهٔ کهنگی snapshot، snapshot کامل تازه بسازید. وجود `--reuse` به معنی استفاده از جدیدترین کد نیست.

## معادل Linux

روی checkout با LF و mode درست:

```sh
docker build --platform linux/amd64 --progress=plain --target slim \
  -f docker/prod/Dockerfile \
  -t ghcr.io/amirvaziry7/openproject:18.0.0-fa.YYYYMMDD-REVISION .
```

target نسخهٔ BIM، `slim-bim` است و انتخاب آن باید با edition نصب هماهنگ باشد. فایل `persian.seed-overrides.Dockerfile` مربوط به مرحلهٔ قدیمی seed-only بود؛ برای تغییر تقویم، کد و assetهای فعلی جای build کامل را نمی‌گیرد.

## هویت ایمیج نصب‌شده

```text
Tag:
ghcr.io/amirvaziry7/openproject:18.0.0-fa.18-ef70aff4adc

Image ID:
sha256:f602eeb0038865119ad0b8c213be4db41fd9e6e051c18df3a432d04319d62bc2

Source manifest SHA256:
c725733acf4ce261401f97c2c094eede3ad7ced24a466d65862c92ee7ffcda35

Archive SHA256:
90da304b45014a843cedbd2fe95e0eb2f9c77d2c3b72aa056f57bb3dc5e6a15d
```

tag این ایمیج به پایهٔ `ef70aff4adc` اشاره می‌کند؛ تغییر شفاف‌سازی لوگو هنگام build روی همان پایه وجود داشت و بعداً در `cdd80923d5b` commit شد. برای هویت دقیق این artifact از manifest و Image ID استفاده کنید، نه استنباط اینکه همهٔ ورودی‌ها دقیقاً همان commit درج‌شده در tag بوده‌اند.

## انتقال بدون registry

مسیر واقعی استفاده‌شده، export محلی، انتقال از مسیر SSH موجود و load روی سرور بود:

```powershell
docker image save --output tmp/production-rollout/openproject-fa18.tar ghcr.io/amirvaziry7/openproject:18.0.0-fa.18-ef70aff4adc
Get-FileHash tmp/production-rollout/openproject-fa18.tar -Algorithm SHA256
```

پس از انتقال کامل و تطبیق SHA256، روی سرور:

```sh
docker image load --input /opt/apps/openproject/rollout-fa-20261114T183957Z/openproject-fa18.tar
docker image inspect ghcr.io/amirvaziry7/openproject:18.0.0-fa.18-ef70aff4adc --format '{{.Id}}'
```

این load برای استقرار ثبت‌شده انجام شده است؛ مثال، دستور برای بازسازی وضعیت جدید نیست. export/import به معنی اجرای برنامه یا migration نیست.

## انتشار و شناسه‌ها

هیچ `docker push` برای این ایمیج انجام نشده است. نام GHCR صرفاً tag محلی نیز می‌تواند باشد. Image ID محلی، SHA فایل archive، SHA manifest منابع و registry digest چهار مفهوم متفاوت‌اند. digest قابل‌استفاده با `image@sha256:...` باید از registry پس از انتشار واقعی گرفته شود؛ Image ID ثبت‌شده را جای آن قرار ندهید.

انتشار ایمیج و push کد نیاز به مجوز جداگانه دارند. فایل‌های env، dump، browser session، کلید و گزارش resolved خصوصی نباید وارد context یا Git شوند.
