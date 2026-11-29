FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY Jamal.Api/Jamal.Api.csproj Jamal.Api/
RUN dotnet restore Jamal.Api/Jamal.Api.csproj
COPY Jamal.Api/ Jamal.Api/
RUN dotnet publish Jamal.Api/Jamal.Api.csproj -c Release -o /app/publish

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime
WORKDIR /app
COPY --from=build /app/publish .
ENV ASPNETCORE_URLS=http://+:8080
EXPOSE 8080
ENTRYPOINT ["dotnet", "Jamal.Api.dll"]
