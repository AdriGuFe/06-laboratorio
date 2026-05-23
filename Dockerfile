FROM node:24-alpine AS build-frontend
WORKDIR /usr/app
COPY frontend/package*.json ./
RUN npm install --silent
COPY frontend/ ./
RUN npm run build

FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build-backend
WORKDIR /src
COPY backend/*.csproj ./
RUN dotnet restore
COPY backend/ ./
RUN dotnet publish -c Release -o out

FROM mcr.microsoft.com/dotnet/sdk:8.0 AS final
WORKDIR /app
COPY --from=build-backend /src/out ./
COPY --from=build-frontend /usr/app/dist ./wwwroot
EXPOSE 3000
CMD ["dotnet", "MangaApi.dll"]