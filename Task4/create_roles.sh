#!/bin/bash

# Скрипт создания ролей RBAC для PropDevelopment в Kubernetes
# Создает ClusterRoles и Roles согласно ролевой модели

set -e

echo "=== Создание ролей RBAC для PropDevelopment ==="

# Создание namespace для продуктовых сред
echo "Создание namespace..."
kubectl create namespace prod-sales --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace prod-tenant --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace prod-finance --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace prod-data --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace prod-smart-home --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace dev --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace staging --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -

echo "✓ Namespace созданы"

# 1. ClusterRole для viewers (только чтение, без секретов)
echo "1. Создание ClusterRole: prop-viewer"
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: prop-viewer
rules:
- apiGroups: [""]
  resources: ["pods", "services", "endpoints", "persistentvolumeclaims", "events", "configmaps", "nodes", "namespaces"]
  verbs: ["get", "list", "watch"]
- apiGroups: [""]
  resources: ["pods/log"]
  verbs: ["get", "list"]
- apiGroups: ["apps"]
  resources: ["deployments", "daemonsets", "replicasets", "statefulsets"]
  verbs: ["get", "list", "watch"]
- apiGroups: ["extensions", "networking.k8s.io"]
  resources: ["ingresses", "networkpolicies"]
  verbs: ["get", "list", "watch"]
- apiGroups: ["metrics.k8s.io"]
  resources: ["pods", "nodes"]
  verbs: ["get", "list"]
EOF

# 2. ClusterRole для developers
echo "2. Создание ClusterRole: prop-developer"
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: prop-developer
rules:
- apiGroups: [""]
  resources: ["pods", "services", "endpoints", "persistentvolumeclaims", "events", "configmaps"]
  verbs: ["get", "list", "watch", "create", "update", "patch", "delete"]
- apiGroups: [""]
  resources: ["pods/log"]
  verbs: ["get", "list"]
- apiGroups: [""]
  resources: ["pods/exec"]
  verbs: ["create"]
- apiGroups: [""]
  resources: ["secrets"]
  verbs: ["get", "list"]
- apiGroups: ["apps"]
  resources: ["deployments", "daemonsets", "replicasets", "statefulsets"]
  verbs: ["get", "list", "watch", "create", "update", "patch", "delete"]
- apiGroups: ["extensions", "networking.k8s.io"]
  resources: ["ingresses"]
  verbs: ["get", "list", "watch", "create", "update", "patch", "delete"]
EOF

# 3. ClusterRole для namespace-admin
echo "3. Создание ClusterRole: prop-namespace-admin"
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: prop-namespace-admin
rules:
- apiGroups: [""]
  resources: ["*"]
  verbs: ["*"]
- apiGroups: ["apps", "extensions", "networking.k8s.io"]
  resources: ["*"]
  verbs: ["*"]
- apiGroups: ["autoscaling"]
  resources: ["*"]
  verbs: ["*"]
- apiGroups: ["batch"]
  resources: ["*"]
  verbs: ["*"]
- apiGroups: ["metrics.k8s.io"]
  resources: ["*"]
  verbs: ["get", "list"]
EOF

# 4. ClusterRole для security-admin
echo "4. Создание ClusterRole: prop-security-admin"
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: prop-security-admin
rules:
- apiGroups: [""]
  resources: ["secrets", "serviceaccounts"]
  verbs: ["*"]
- apiGroups: ["rbac.authorization.k8s.io"]
  resources: ["roles", "rolebindings", "clusterroles", "clusterrolebindings"]
  verbs: ["get", "list", "watch", "create", "update", "patch"]
- apiGroups: ["networking.k8s.io"]
  resources: ["networkpolicies"]
  verbs: ["*"]
- apiGroups: ["policy"]
  resources: ["podsecuritypolicies"]
  verbs: ["*"]
- apiGroups: [""]
  resources: ["events"]
  verbs: ["get", "list", "watch"]
- apiGroups: ["extensions", "apps"]
  resources: ["deployments", "daemonsets", "replicasets", "statefulsets"]
  verbs: ["get", "list", "watch"]
EOF

# 5. ClusterRole для monitoring-operator
echo "5. Создание ClusterRole: prop-monitoring-operator"
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: prop-monitoring-operator
rules:
- apiGroups: [""]
  resources: ["*"]
  verbs: ["get", "list", "watch"]
- apiGroups: [""]
  resources: ["pods/log"]
  verbs: ["get", "list"]
- apiGroups: ["apps", "extensions"]
  resources: ["*"]
  verbs: ["get", "list", "watch"]
- apiGroups: ["monitoring.coreos.com"]
  resources: ["*"]
  verbs: ["*"]
- apiGroups: ["metrics.k8s.io"]
  resources: ["*"]
  verbs: ["*"]
- apiGroups: [""]
  resources: ["services", "endpoints", "pods"]
  verbs: ["get", "list", "watch"]
EOF

# 6. Создание специализированных Role для namespace
echo "6. Создание Role для разработчиков в dev namespace"
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  namespace: dev
  name: prop-dev-full-access
rules:
- apiGroups: [""]
  resources: ["*"]
  verbs: ["*"]
- apiGroups: ["apps", "extensions", "networking.k8s.io", "batch"]
  resources: ["*"]
  verbs: ["*"]
EOF

# 7. Role для monitoring namespace
echo "7. Создание Role для monitoring namespace"
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  namespace: monitoring
  name: prop-monitoring-full-access
rules:
- apiGroups: [""]
  resources: ["*"]
  verbs: ["*"]
- apiGroups: ["apps", "extensions", "monitoring.coreos.com"]
  resources: ["*"]
  verbs: ["*"]
EOF

echo "✓ Все роли созданы успешно!"
echo ""
echo "Созданные ClusterRoles:"
echo "• prop-viewer - для аналитиков и менеджеров"
echo "• prop-developer - для разработчиков и QA"
echo "• prop-namespace-admin - для владельцев продуктов и тимлидов"
echo "• prop-security-admin - для специалистов по ИБ"
echo "• prop-monitoring-operator - для инженеров мониторинга"
echo ""
echo "Созданные Roles:"
echo "• prop-dev-full-access - полный доступ в dev namespace"
echo "• prop-monitoring-full-access - полный доступ в monitoring namespace"
echo ""
echo "Следующий шаг: запустите bind_users_roles.sh для привязки пользователей к ролям"