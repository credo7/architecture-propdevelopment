#!/bin/bash

# Скрипт привязки пользователей к ролям RBAC для PropDevelopment
# Создает RoleBindings и ClusterRoleBindings

set -e

echo "=== Привязка пользователей к ролям RBAC ==="

# 1. ClusterRoleBindings для ролей с доступом ко всему кластеру

echo "1. Привязка DevOps администратора к cluster-admin"
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: ivan-devops-cluster-admin
subjects:
- kind: User
  name: ivan-devops
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: cluster-admin
  apiGroup: rbac.authorization.k8s.io
EOF

echo "2. Привязка специалиста по безопасности к prop-security-admin"
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: maria-security-admin
subjects:
- kind: User
  name: maria-security
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: prop-security-admin
  apiGroup: rbac.authorization.k8s.io
EOF

echo "3. Привязка аналитика к prop-viewer (кластерный доступ на чтение)"
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: anna-analyst-viewer
subjects:
- kind: User
  name: anna-analyst
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: prop-viewer
  apiGroup: rbac.authorization.k8s.io
EOF

echo "4. Привязка инженера мониторинга к prop-monitoring-operator"
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: dmitry-monitoring-operator
subjects:
- kind: User
  name: dmitry-monitoring
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: prop-monitoring-operator
  apiGroup: rbac.authorization.k8s.io
EOF

# 2. RoleBindings для доступа к конкретным namespace

echo "5. Привязка владельца продукта к админу namespace prod-sales"
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: alex-product-owner-sales-admin
  namespace: prod-sales
subjects:
- kind: User
  name: alex-product-owner
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: prop-namespace-admin
  apiGroup: rbac.authorization.k8s.io
EOF

echo "6. Привязка тимлида к админу namespace prod-tenant"
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: elena-teamlead-tenant-admin
  namespace: prod-tenant
subjects:
- kind: User
  name: elena-teamlead
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: prop-namespace-admin
  apiGroup: rbac.authorization.k8s.io
EOF

echo "7. Привязка разработчика к dev namespace с полными правами"
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: sergey-developer-dev-access
  namespace: dev
subjects:
- kind: User
  name: sergey-developer
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: Role
  name: prop-dev-full-access
  apiGroup: rbac.authorization.k8s.io
EOF

echo "8. Привязка разработчика к роли prop-developer для других namespace"
for ns in prod-sales prod-tenant prod-finance prod-data staging; do
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: sergey-developer-${ns}
  namespace: ${ns}
subjects:
- kind: User
  name: sergey-developer
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: prop-developer
  apiGroup: rbac.authorization.k8s.io
EOF
done

echo "9. Привязка QA инженера к роли prop-developer"
for ns in dev staging prod-sales prod-tenant; do
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: pavel-qa-${ns}
  namespace: ${ns}
subjects:
- kind: User
  name: pavel-qa
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: prop-developer
  apiGroup: rbac.authorization.k8s.io
EOF
done

echo "10. Привязка инженера мониторинга к monitoring namespace"
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: dmitry-monitoring-namespace
  namespace: monitoring
subjects:
- kind: User
  name: dmitry-monitoring
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: Role
  name: prop-monitoring-full-access
  apiGroup: rbac.authorization.k8s.io
EOF

# 3. Дополнительные привязки для smart-home namespace
echo "11. Привязка владельца продукта к smart-home namespace"
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: alex-product-owner-smart-home
  namespace: prod-smart-home
subjects:
- kind: User
  name: alex-product-owner
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: prop-namespace-admin
  apiGroup: rbac.authorization.k8s.io
EOF

echo "12. Привязка разработчика к smart-home namespace"
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: sergey-developer-smart-home
  namespace: prod-smart-home
subjects:
- kind: User
  name: sergey-developer
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: prop-developer
  apiGroup: rbac.authorization.k8s.io
EOF

echo "✓ Все привязки созданы успешно!"
echo ""
echo "=== Итоговая ролевая модель ==="
echo ""
echo "ClusterRoleBindings (глобальный доступ):"
echo "• ivan-devops → cluster-admin (полный доступ к кластеру)"
echo "• maria-security → prop-security-admin (управление безопасностью)"
echo "• anna-analyst → prop-viewer (чтение всех ресурсов)"
echo "• dmitry-monitoring → prop-monitoring-operator (мониторинг кластера)"
echo ""
echo "RoleBindings по namespace:"
echo "• alex-product-owner → admin в prod-sales, prod-smart-home"
echo "• elena-teamlead → admin в prod-tenant"
echo "• sergey-developer → полный доступ в dev, ограниченный в prod-*"
echo "• pavel-qa → developer в dev, staging, prod-sales, prod-tenant"
echo "• dmitry-monitoring → полный доступ в monitoring"
echo ""
echo "=== Тестирование доступа ==="
echo ""
echo "Для тестирования используйте команды:"
echo ""
echo "# Тест доступа разработчика (должен работать)"
echo "kubectl --kubeconfig=certs/sergey-developer-kubeconfig get pods -n dev"
echo ""
echo "# Тест доступа аналитика (должен работать только на чтение)"
echo "kubectl --kubeconfig=certs/anna-analyst-kubeconfig get deployments --all-namespaces"
echo ""
echo "# Тест запрещенного доступа разработчика к секретам (должен быть запрещен)"
echo "kubectl --kubeconfig=certs/sergey-developer-kubeconfig get secrets -n prod-sales"
echo ""
echo "# Тест доступа администратора безопасности к секретам (должен работать)"
echo "kubectl --kubeconfig=certs/maria-security-kubeconfig get secrets --all-namespaces"
echo ""
echo "# Создание тестового пода разработчиком в dev (должно работать)"
echo "kubectl --kubeconfig=certs/sergey-developer-kubeconfig run test-pod --image=nginx -n dev"
echo ""
echo "# Попытка создания пода разработчиком в prod (должна быть запрещена для критических namespace)"
echo "kubectl --kubeconfig=certs/sergey-developer-kubeconfig run test-pod --image=nginx -n prod-finance"