# Azure Blob Storage

La plantilla `main.bicep` invoca el módulo reutilizable `modules/storage.bicep` para los
dos entornos. Los archivos `.bicepparam` definen el nombre del entorno y el período de
retención sin duplicar la infraestructura:

| Entorno | Archivo de parámetros | Retención de blobs eliminados |
| --- | --- | ---: |
| dev | `parameters/dev.bicepparam` | 7 días |
| test | `parameters/test.bicepparam` | 30 días |

Ambos parámetros fijan la región `eastus`. La política de regiones de la suscripción
actualmente no permite desplegar en East US; será necesario autorizarla para realizar
despliegues. Los snapshots Bicep validan la configuración prevista, no la autorización
de despliegue.

La cuenta de Storage deshabilita el acceso público a blobs, exige HTTPS y TLS 1.2.
El contenedor `private-data` tiene `publicAccess: 'None'`. La política de eliminación
temporal de blobs se configura en el servicio Blob mediante `deleteRetentionPolicy`.

## Validación

Desde la raíz del repositorio, compilar y ejecutar el linter:

```powershell
az bicep build --file infra/main.bicep --stdout | Out-Null
az bicep lint --file infra/main.bicep
az bicep build-params --file infra/parameters/dev.bicepparam --outfile infra/snapshots/dev.parameters.json
az bicep build-params --file infra/parameters/test.bicepparam --outfile infra/snapshots/test.parameters.json
```

Los snapshots de `snapshots/dev.json` y `snapshots/test.json` son el resultado
`what-if` de Azure Resource Manager para cada archivo de parámetros. Se generan sin
aplicar cambios y se guardan como JSON con:

```powershell
az deployment group what-if --resource-group <grupo-de-recursos> `
  --name blob-storage-dev --template-file infra/main.bicep `
  --parameters infra/parameters/dev.bicepparam --result-format FullResourcePayloads `
  --no-pretty-print --output json | Set-Content -Encoding utf8 infra/snapshots/dev.json

az deployment group what-if --resource-group <grupo-de-recursos> `
  --name blob-storage-test --template-file infra/main.bicep `
  --parameters infra/parameters/test.bicepparam --result-format FullResourcePayloads `
  --no-pretty-print --output json | Set-Content -Encoding utf8 infra/snapshots/test.json
```

## Referencias oficiales

- [Microsoft.Storage/storageAccounts](https://learn.microsoft.com/azure/templates/microsoft.storage/storageaccounts)
- [Microsoft.Storage/storageAccounts/blobServices](https://learn.microsoft.com/azure/templates/microsoft.storage/storageaccounts/blobservices)
- [Microsoft.Storage/storageAccounts/blobServices/containers](https://learn.microsoft.com/azure/templates/microsoft.storage/storageaccounts/blobservices/containers)
- [Archivos de parámetros Bicep](https://learn.microsoft.com/azure/azure-resource-manager/bicep/parameter-files)
- [Linter Bicep](https://learn.microsoft.com/azure/azure-resource-manager/bicep/linter)
