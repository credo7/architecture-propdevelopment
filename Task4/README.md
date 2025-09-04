# Настройка RBAC в Kubernetes для PropDevelopment

Данный репозиторий содержит скрипты для настройки ролевой модели доступа (RBAC) в кластере Kubernetes для компании PropDevelopment.

## Структура файлов

- `rbac_roles_table.md` - таблица ролей и полномочий
- `create_users.sh` - создание пользователей и их сертификатов
- `create_roles.sh` - создание ролей RBAC в кластере  
- `bind_users_roles.sh` - привязка пользователей к ролям
- `README.md` - данная инструкция

## Предварительные требования

1. Установленный и запущенный Minikube
2. Установленный kubectl с доступом к кластеру
3. OpenSSL для генерации сертификатов
4. Права администратора кластера для выполнения скриптов

## Порядок выполнения

### 1. Запуск Minikube

```bash
# Запуск пустого кластера Minikube
minikube start

# Проверка статуса
minikube status
kubectl cluster-info
```

### 2. Создание пользователей

```bash
# Делаем скрипт исполняемым и запускаем
chmod +x create_users.sh
./create_users.sh
```

Скрипт создаст:
- Приватные ключи для каждого пользователя
- Сертификаты, подписанные CA кластера
- Kubeconfig файлы для аутентификации пользователей

### 3. Создание ролей

```bash
# Делаем скрипт исполняемым и запускаем
chmod +x create_roles.sh  
./create_roles.sh
```

Скрипт создаст:
- Необходимые namespace для разных сред
- ClusterRoles для различных уровней доступа
- Специализированные Roles для отдельных namespace

### 4. Привязка пользователей к ролям

```bash
# Делаем скрипт исполняемым и запускаем
chmod +x bind_users_roles.sh
./bind_users_roles.sh
```

Скрипт создаст:
- ClusterRoleBindings для глобальных ролей
- RoleBindings для доступа к конкретным namespace

## Созданные пользователи

| Пользователь | Роль | Доступ |
|-------------|------|---------|
| ivan-devops | cluster-admin | Полный доступ ко всему кластеру |
| maria-security | prop-security-admin | Управление безопасностью, секретами, RBAC |
| alex-product-owner | prop-namespace-admin | Админ в prod-sales, prod-smart-home |
| elena-teamlead | prop-namespace-admin | Админ в prod-tenant |
| sergey-developer | prop-developer | Разработка в dev, ограниченный доступ в prod |
| pavel-qa | prop-developer | QA в dev, staging, некоторые prod namespace |
| anna-analyst | prop-viewer | Чтение всех ресурсов кластера |
| dmitry-monitoring | prop-monitoring-operator | Мониторинг кластера и namespace monitoring |

## Созданные namespace

- `prod-sales` - сервисы для клиентов
- `prod-tenant` - сервисы для собственников
- `prod-finance` - финансовые системы
- `prod-data` - системы обработки данных
- `prod-smart-home` - сервисы умного дома
- `dev` - среда разработки
- `staging` - среда тестирования  
- `monitoring` - системы мониторинга

## Тестирование доступа

### Примеры разрешенных операций:

```bash
# Разработчик создает pod в dev namespace
kubectl --kubeconfig=certs/sergey-developer-kubeconfig run test-pod --image=nginx -n dev

# Аналитик читает информацию о подах
kubectl --kubeconfig=certs/anna-analyst-kubeconfig get pods --all-namespaces

# Владелец продукта управляет deployments в своем namespace
kubectl --kubeconfig=certs/alex-product-owner-kubeconfig get deployments -n prod-sales

# Специалист по безопасности читает секреты
kubectl --kubeconfig=certs/maria-security-kubeconfig get secrets --all-namespaces
```

### Примеры запрещенных операций:

```bash
# Разработчик не может читать секреты в production
kubectl --kubeconfig=certs/sergey-developer-kubeconfig get secrets -n prod-sales
# Ожидается: Error from server (Forbidden)

# Аналитик не может создавать ресурсы
kubectl --kubeconfig=certs/anna-analyst-kubeconfig run test --image=nginx -n dev  
# Ожидается: Error from server (Forbidden)

# QA инженер не может получить доступ к финансовым системам
kubectl --kubeconfig=certs/pavel-qa-kubeconfig get pods -n prod-finance
# Ожидается: Error from server (Forbidden)
```

## Безопасность

Реализованные принципы безопасности:

1. **Принцип минимальных привилегий** - каждая роль имеет только необходимые права
2. **Разделение ответственности** - критические операции выделены в отдельные роли
3. **Namespace изоляция** - продуктовые среды изолированы друг от друга
4. **Аудит доступа** - все операции логируются системой RBAC

## Управление и обслуживание

### Добавление нового пользователя

1. Отредактируйте `create_users.sh`, добавив вызов `create_user`
2. Отредактируйте `bind_users_roles.sh`, добавив соответствующие привязки
3. Выполните скрипты заново

### Изменение прав роли

1. Отредактируйте соответствующую роль в `create_roles.sh`  
2. Примените изменения: `kubectl apply -f -` с новой конфигурацией роли

### Отзыв доступа

```bash
# Удаление пользователя из роли
kubectl delete rolebinding username-binding -n namespace
kubectl delete clusterrolebinding username-cluster-binding
```

## Соответствие требованиям PropDevelopment

Данная ролевая модель учитывает:

- Доменную структуру компании (продажи, ЖКУ, финансы, данные)
- Функциональные и операционные команды  
- Требования безопасности для работы с персональными данными
- Необходимость изоляции критических систем
- Потребности в мониторинге и аудите

Модель полностью соответствует принципам безопасности, выявленным в предыдущих заданиях по аудиту безопасности PropDevelopment.