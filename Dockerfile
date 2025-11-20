FROM node:20-bullseye as front-builder
RUN	npm install gulp cross-env -g
WORKDIR /src
COPY ["Demosite/package.json", "Demosite/package-lock.json", "Demosite/"]

WORKDIR /src/Demosite
RUN npm ci
COPY ["Demosite", "/src/Demosite/"]
RUN node ./node_modules/gulp/bin/gulp.js --color --gulpfile gulpfile.js build-js
RUN node ./node_modules/gulp/bin/gulp.js --color --gulpfile gulpfile.js build-css

FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build-env
LABEL stage=intermediate

WORKDIR /src
COPY *.sln nuget.config ./
ADD projectfiles.tar .
RUN dotnet restore

COPY . .

WORKDIR /src/Demosite
COPY --from=front-builder /src/Demosite/wwwroot /src/Demosite/wwwroot
RUN dotnet publish "Demosite.csproj" -c Release -o /app/out -f net8.0

FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS base

ARG SERVICE_NAME
ENV SERVICE_NAME=${SERVICE_NAME:-QA.Engine.Demosite}

ARG SERVICE_VERSION
ENV SERVICE_VERSION=${SERVICE_VERSION:-0.0.0.0}

WORKDIR /app
COPY ./Fonts/Marlboro.ttf ./
RUN mkdir -p /usr/share/fonts/truetype/
RUN install -m644 Marlboro.ttf /usr/share/fonts/truetype/
COPY --from=build-env /app/out .
EXPOSE 80
ENTRYPOINT ["dotnet", "Demosite.dll", "--urls", "http://*:80"]
