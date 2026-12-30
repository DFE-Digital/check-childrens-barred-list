#!/usr/bin/env bash

set -eu

NAMESPACE=$(jq -r '.namespace' terraform/aks/config/${CONFIG}.tfvars.json)

### Deploy maintenance app ###
echo Update image tag in the maintenance deployment manifest
perl -p -e "s/#MAINTENANCE_IMAGE_TAG#/${MAINTENANCE_IMAGE_TAG}/" maintenance_page/manifests/maintenance/deployment_maintenance.yml.tmpl \
    > maintenance_page/manifests/maintenance/deployment_maintenance.yml

echo Create maintenance deployment
kubectl apply -n ${NAMESPACE} -f maintenance_page/manifests/maintenance/deployment_maintenance.yml

# Traffic only moves once the page can serve it. Switching first leaves users on
# 503s until the pods are up, and indefinitely if the image cannot be pulled.
echo Wait for the maintenance app to be ready
kubectl rollout status -n ${NAMESPACE} deployment/check-childrens-barred-list-maintenance --timeout=300s

echo Create maintenance service
kubectl apply -n ${NAMESPACE} -f maintenance_page/manifests/maintenance/service_maintenance.yml

echo Create maintenance ingress
kubectl apply -n ${NAMESPACE} -f maintenance_page/manifests/${CONFIG}/ingress_maintenance.yml

### Change ingress ###
# Front Door passes the public hostname through (null_host_header in
# terraform/custom_domains/environment_domains/main.tf), so users arrive on the
# ingress terraform creates for gov_uk_host_names, not the internal one.
echo Configure external ingress to point at the maintenance app
kubectl apply -n ${NAMESPACE} -f maintenance_page/manifests/${CONFIG}/ingress_external_to_maintenance.yml

echo Configure internal ingress to point at the maintenance app
kubectl apply -n ${NAMESPACE} -f maintenance_page/manifests/${CONFIG}/ingress_internal_to_maintenance.yml

echo Maintenance page enabled at main URL
if [[ "${TEMP_ROUTE:-true}" == "true" ]]; then
  echo Create temp ingress
  kubectl apply -n ${NAMESPACE} -f maintenance_page/manifests/${CONFIG}/ingress_temp_to_main.yml
  # Retrieve the teacherservices.cloud internal domain from the temp ingress manifest
  TEMP_URL=$(awk '/name:.*cloud/ {print $2}' ./maintenance_page/manifests/${CONFIG}/ingress_temp_to_main.yml)
  echo Application available for testing at https://${TEMP_URL}
else
  kubectl -n ${NAMESPACE} delete --ignore-not-found=true -f maintenance_page/manifests/${CONFIG}/ingress_temp_to_main.yml
  echo Temporary maintenance route not created or removed
fi
