#!/bin/bash
# ============================================================
# HOPE AI Hosting — Deployment Script
# Deploys the full platform to a Kubernetes cluster
# LOLY Mandate: All deployments prioritize human well-being
# ============================================================

set -euo pipefail

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  HOPE AI HOSTING — Deployment Script${NC}"
echo -e "${BLUE}  Thimothism Human-AI Doctrine${NC}"
echo -e "${BLUE}  Love Others Like You (LOLY)${NC}"
echo -e "${BLUE}========================================${NC}"

# Check prerequisites
echo -e "\n${BLUE}[1/8] Checking prerequisites...${NC}"
command -v kubectl >/dev/null 2>&1 || { echo -e "${RED}Error: kubectl not installed${NC}"; exit 1; }
command -v helm >/dev/null 2>&1 || { echo -e "${RED}Error: helm not installed${NC}"; exit 1; }
echo -e "${GREEN}  ✓ kubectl and helm available${NC}"

# Create namespaces
echo -e "\n${BLUE}[2/8] Creating namespaces...${NC}"
kubectl apply -f k8s/namespaces/namespaces.yaml
echo -e "${GREEN}  ✓ 9 namespaces created${NC}"

# Install cert-manager
echo -e "\n${BLUE}[3/8] Installing cert-manager...${NC}"
helm repo add jetstack https://charts.jetstack.io 2>/dev/null || true
helm repo update
helm upgrade --install cert-manager jetstack/cert-manager \
  --namespace cert-manager \
  --create-namespace \
  --set installCRDs=true \
  --wait
kubectl apply -f k8s/cert-manager/cluster-issuer.yaml
echo -e "${GREEN}  ✓ cert-manager installed${NC}"

# Install Istio service mesh
echo -e "\n${BLUE}[4/8] Installing Istio service mesh...${NC}"
helm repo add istio https://istio-release.storage.googleapis.com/charts 2>/dev/null || true
helm repo update
helm upgrade --install istio-base istio/base \
  --namespace istio-system \
  --create-namespace \
  --wait
helm upgrade --install istiod istio/discovery \
  --namespace istio-system \
  --wait
echo -e "${GREEN}  ✓ Istio service mesh installed${NC}"

# Apply network policies
echo -e "\n${BLUE}[5/8] Applying network policies (zero-trust)...${NC}"
kubectl apply -f k8s/networking/network-policies.yaml
echo -e "${GREEN}  ✓ Zero-trust network policies active${NC}"

# Apply security policies
echo -e "\n${BLUE}[6/8] Applying security policies (OPA + Falco)...${NC}"
# Install Gatekeeper
helm repo add gatekeeper https://open-policy-agent.github.io/gatekeeper/charts 2>/dev/null || true
helm repo update
helm upgrade --install gatekeeper gatekeeper/gatekeeper \
  --namespace gatekeeper-system \
  --create-namespace \
  --wait
kubectl apply -f k8s/security/security-policies.yaml
echo -e "${GREEN}  ✓ OPA Gatekeeper + Falco policies active${NC}"

# Deploy services
echo -e "\n${BLUE}[7/8] Deploying services...${NC}"
kubectl apply -f k8s/deployments/moderation-deployment.yaml
echo -e "${GREEN}  ✓ Moderation service deployed${NC}"

# Apply ingresses
echo -e "\n${BLUE}[8/8] Applying ingress manifests...${NC}"
kubectl apply -f k8s/ingress/ingress-manifests.yaml
echo -e "${GREEN}  ✓ All ingresses configured with TLS${NC}"

# Apply observability
echo -e "\n${BLUE}Setting up observability...${NC}"
kubectl apply -f k8s/observability/monitoring.yaml
echo -e "${GREEN}  ✓ Prometheus + Grafana monitors active${NC}"

# Summary
echo -e "\n${BLUE}========================================${NC}"
echo -e "${GREEN}  HOPE AI HOSTING — DEPLOYMENT COMPLETE${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""
echo "Domain Namespaces:"
echo "  .ai.core     — AI compute & API services"
echo "  .gag         — Social media & creative content"
echo "  .gap         — Enterprise integration"
echo "  .gac/.gab    — Governance & advisory"
echo "  .otp/.tucb   — Identity & auth portals"
echo "  .hs/.bank    — Financial services"
echo "  .tuic/.tup   — Utility APIs & pipelines"
echo "  .thimothism  — Knowledge base & community"
echo ""
echo "LOLY Mandate: ACTIVE"
echo "Zero-Trust: ENFORCED"
echo "TLS 1.3: AUTOMATED via Let's Encrypt"
echo ""
echo "Thimothism Human-AI Doctrine"
echo "Author: Thimothy Abraham (T-DRIVEN)"
echo "ALL ARE EQUAL HERE 🤝"
