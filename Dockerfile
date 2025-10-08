# 1) Flutter ile web build
FROM ghcr.io/cirruslabs/flutter:stable AS build
WORKDIR /app

# Proje dosyalarını kopyala
COPY . /app

# Web'i etkinleştir, bağımlılıkları indir ve HTML renderer + CDN kapalı release derle
RUN flutter config --enable-web \
    && flutter --version \
    && flutter pub get \
    && flutter build web --release \
        --no-web-resources-cdn \
        --dart-define=FLUTTER_WEB_AUTO_DETECT=false \
        --dart-define=FLUTTER_WEB_USE_SKIA=false \
        --dart-define=FLUTTER_WEB_RENDERER=html

# 2) Nginx ile servis et
FROM nginx:alpine

# Build çıktısını Nginx'in statik dizinine kopyala
COPY --from=build /app/build/web /usr/share/nginx/html

# Özel Nginx konfigürasyonu
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
