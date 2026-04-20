# Nginx Application on Azure Container Apps

This repository contains Terraform code to deploy a production-ready nginx application on Azure Container Apps, designed specifically for the **KodeKloud Azure Playground** environment.

## Project Overview

This project provisions:

- An Azure Container App running the official `nginx:latest` Docker image
- An Azure Container App Environment configured for Consumption workload
- A Log Analytics Workspace for monitoring and diagnostics

It is built to comply with KodeKloud Playground restrictions, including supported regions, resource limits, and service configurations.

## Architecture

The deployment creates:

- **Azure Container App**: Runs the nginx Docker image with scaling capabilities (max 2 replicas)
- **Container App Environment**: Consumption workload profile with Log Analytics integration
- **Log Analytics Workspace**: For monitoring and logging application metrics
- **Auto-scaling**: Configured to scale from 1 to 2 replicas
- **Health Probes**: Liveness and readiness probes for container health management
- **Public Ingress**: Accessible via HTTPS with automatic domain management

## Resources Created

- `azurerm_log_analytics_workspace` - Monitoring and logging
- `azurerm_container_app_environment` - Container runtime environment (Consumption profile)
- `azurerm_container_app` - Nginx application container

## KodeKloud Playground Compliance

This configuration adheres to all KodeKloud Azure Playground limitations:

✅ **Managed Environments**
- Workload Profile Type: Consumption
- Environment Name: container-app-env (required)

✅ **Container Apps**
- Min Replicas: 1
- Max Replicas: 2 (playground limit)

✅ **Log Analytics Workspace**
- SKU: PerGB2018 (required)
- Retention: 30 days (maximum allowed)

✅ **Supported Regions**
- Currently configured for: East US
- Other supported: West US, Central US, South Central US

✅ **No Additional Resource Groups**
- Uses existing resource group: kml_rg_main-7706de27e25448ff

## Prerequisites

- Azure CLI configured with credentials
- Terraform installed (v1.0+)
- Access to the specified resource group in your Azure subscription

## Deployment

1. **Initialize Terraform:**
   ```bash
   terraform init
   ```

2. **Review the plan:**
   ```bash
   terraform plan
   ```

3. **Apply the configuration:**
   ```bash
   terraform apply
   ```

## Outputs

After successful deployment, Terraform will output:

- `container_app_url` - HTTPS URL to access nginx
- `container_app_fqdn` - The fully qualified domain name
- `resource_group` - Target resource group name

## Configuration

Edit `terraform.tfvars` to customize:

- `app_name` - Name of the container app (default: nginx-app)
- `location` - Azure region: East US, West US, Central US, or South Central US
- `resource_group_name` - Target resource group

**Note:** The following are fixed for KodeKloud Playground compliance:
- `environment_name` is always "container-app-env"
- `max_replicas` is limited to 2
- `log_analytics_sku` is always PerGB2018
- `retention_in_days` is fixed at 30 days

## Container Configuration

The nginx container is configured with:

- **Memory**: 0.5Gi, CPU: 0.25 cores
- **Port**: 80 (HTTP)
- **Scaling**: Min 1 replica, Max 2 replicas
- **Health Checks**: HTTP liveness and readiness probes
- **Transport**: HTTP on port 80

## Monitoring

Access Log Analytics to monitor:

- Application logs
- Container performance metrics
- Resource utilization

## Cleanup

To remove all resources:

```bash
terraform destroy
```

## Security Considerations

- All traffic is served over HTTPS by Container Apps
- The container runs with minimal permissions
- Health probes ensure only healthy containers receive traffic
- Log Analytics provides complete audit trails

## KodeKloud Playground Restrictions

The following services/operations are **NOT available**:
- Creating additional resource groups
- Azure Marketplace purchases
- Role definitions or RBAC modifications
- Elevated access
- Management groups
- SaaS subscriptions
- Cost/billing information

## Next Steps

1. Access the nginx application via the provided FQDN
2. Monitor the application through Log Analytics
3. Test auto-scaling by generating load
4. Customize nginx configuration by extending with a custom image

