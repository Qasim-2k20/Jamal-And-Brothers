FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY src/backend/*.sln src/backend/ 2>/dev/null || true
COPY src/backend/ src/backend/
RUN dotnet restore src/backend/Jamal.Api/Jamal.Api.csproj
RUN dotnet publish src/backend/Jamal.Api/Jamal.Api.csproj -c Release -o /app/publish

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime
WORKDIR /app
COPY --from=build /app/publish .
ENV ASPNETCORE_URLS=http://+:8080
EXPOSE 8080
ENTRYPOINT ["dotnet", "Jamal.Api.dll"]
