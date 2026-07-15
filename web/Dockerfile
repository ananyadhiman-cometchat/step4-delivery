FROM node:22-alpine AS build

WORKDIR /app

COPY package*.json ./
# CometChat Angular UIKit 5.0.4 caps its peer at @angular/common <22, but the app is on Angular 22 →
# strict `npm ci` fails ERESOLVE. Accept the peer mismatch (the kit's components still compile on 22).
RUN npm ci --legacy-peer-deps

COPY . .
RUN npx ng build --configuration production

FROM nginx:alpine

COPY --from=build /app/dist/web/browser /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 3000

CMD ["nginx", "-g", "daemon off;"]
