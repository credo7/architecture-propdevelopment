#!/bin/bash

# Скрипт создания пользователей Kubernetes для PropDevelopment
# Создает сертификаты и kubeconfig файлы для пользователей

set -e

echo "=== Создание пользователей Kubernetes для PropDevelopment ==="

# Создание директории для сертификатов
mkdir -p certs
cd certs

# Функция создания пользователя
create_user() {
    local username=$1
    local group=$2

    echo "Создание пользователя: $username в группе: $group"

    # Генерация приватного ключа
    openssl genrsa -out "${username}.key" 2048

    # Создание запроса на подпись сертификата
    openssl req -new -key "${username}.key" -out "${username}.csr" -subj "/CN=${username}/O=${group}"

    # Подпись сертификата CA кластера (Minikube)
    openssl x509 -req -in "${username}.csr" -CA ~/.minikube/ca.crt -CAkey ~/.minikube/ca.key \
        -CAcreateserial -out "${username}.crt" -days 365

    # Создание kubeconfig файла для пользователя
    kubectl config set-cluster minikube --server=https://$(minikube ip):8443 \
        --certificate-authority=~/.minikube/ca.crt --kubeconfig="${username}-kubeconfig"

    kubectl config set-credentials "${username}" \
        --client-certificate="${username}.crt" \
        --client-key="${username}.key" \
        --kubeconfig="${username}-kubeconfig"

    kubectl config set-context "${username}-context" \
        --cluster=minikube \
        --user="${username}" \
        --kubeconfig="${username}-kubeconfig"

    kubectl config use-context "${username}-context" --kubeconfig="${username}-kubeconfig"

    echo "✓ Пользователь $username создан successfully"
    echo "  Kubeconfig файл: ${username}-kubeconfig"
    echo ""
}

# Создание пользователей для каждой роли

echo "1. Создание DevOps администратора..."
create_user "ivan-devops" "system:masters"

echo "2. Создание специалиста по безопасности..."
create_user "maria-security" "security-admins"

echo "3. Создание владельца продукта (namespace admin)..."
create_user "alex-product-owner" "namespace-admins"

echo "4. Создание разработчика..."
create_user "sergey-developer" "developers"

echo "5. Создание аналитика (viewer)..."
create_user "anna-analyst" "viewers"

echo "6. Создание инженера мониторинга..."
create_user "dmitry-monitoring" "monitoring-operators"

echo "7. Создание тимлида..."
create_user "elena-teamlead" "namespace-admins"

echo "8. Создание QA инженера..."
create_user "pavel-qa" "developers"

cd ..

echo "=== Все пользователи созданы успешно ==="
echo ""
echo "Следующие шаги:"
echo "1. Запустите create_roles.sh для создания ролей"
echo "2. Запустите bind_users_roles.sh для привязки пользователей к ролям"
echo ""
echo "Созданные пользователи:"
echo "• ivan-devops (DevOps админ)"
echo "• maria-security (Специалист по ИБ)"
echo "• alex-product-owner (Владелец продукта)"
echo "• sergey-developer (Разработчик)"
echo "• anna-analyst (Аналитик)"
echo "• dmitry-monitoring (Инженер мониторинга)"
echo "• elena-teamlead (Тимлид)"
echo "• pavel-qa (QA инженер)"
echo ""
echo "Для тестирования доступа используйте:"
echo "kubectl --kubeconfig=certs/[username]-kubeconfig get pods"