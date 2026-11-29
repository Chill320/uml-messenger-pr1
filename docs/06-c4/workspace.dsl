workspace "Мессенджер" "Архитектура варианта 5" {
  model {
    user = person "Пользователь" "Регистрируется, общается и смотрит статусы"
    admin = person "Администратор группы" "Управляет участниками и ролями"
    sms = softwareSystem "SMS-провайдер" "Доставляет коды подтверждения" "External"
    push = softwareSystem "Push-сервис" "Уведомляет устройства о новых сообщениях" "External"
    messenger = softwareSystem "Мессенджер" "Личные и групповые чаты, присутствие и офлайн-доставка" {
      app = container "Мобильный клиент" "Чаты, локальный кэш, повтор отправки и ACK" "Flutter / Dart"
      api = container "Backend API" "Регистрация, чаты и доставка по активным сессиям" "Kotlin / Spring Boot" {
        edge = component "REST и WebSocket" "Транспорт и проверка сессии" "Spring MVC / WebSocket"
        accounts = component "Регистрация и присутствие" "КодПодтверждения, Пользователь, Устройство" "Kotlin"
        chats = component "Управление чатами" "Чат, ЛичныйЧат, Группа, Участие" "Kotlin"
        messages = component "Приём сообщений" "Сообщение, Чат и ключ повтора" "Kotlin"
        delivery = component "Доставка и история" "Доставка, ACK, выдача по активным участиям" "Kotlin"
        attachments = component "Обработка вложений" "Вложение и загрузка частями" "Kotlin"
        data = component "Доступ к данным" "Хранилища accounts, chats и messaging" "Spring JDBC"
      }
      worker = container "Фоновый обработчик" "Повторяет push и завершает просроченные доставки" "Kotlin / Spring Boot"
      db = container "Основная БД" "Аккаунты, чаты, сообщения, доставки и задания push" "PostgreSQL" "Database"
      files = container "Хранилище вложений" "Байты файлов и части незавершённых загрузок" "S3-совместимое хранилище" "Database"
    }

    user -> messenger "Регистрируется, общается и читает статусы" "HTTPS/WSS"
    admin -> messenger "Управляет участниками и ролями" "HTTPS"
    messenger -> sms "Заказывает отправку кода" "HTTPS"
    messenger -> push "Заказывает уведомление без текста" "HTTPS"

    user -> app "Регистрируется, общается и читает статусы" "Интерфейс приложения"
    admin -> app "Управляет участниками и ролями" "Интерфейс приложения"
    app -> api "Отправляет сообщения, получает историю и подтверждает доставку" "HTTPS/JSON, WSS"
    api -> app "Передаёт сообщения и статусы" "WSS"
    api -> db "Читает и сохраняет доменные записи и задания push" "JDBC/TLS"
    worker -> db "Забирает задания push и завершает просроченные доставки" "JDBC/TLS"
    api -> files "Записывает и читает вложения" "S3 API/HTTPS"
    api -> sms "Заказывает отправку кода" "HTTPS"
    worker -> push "Заказывает уведомление без текста" "HTTPS"

    app -> edge "Запрашивает операции и подключается" "HTTPS/JSON, WSS"
    edge -> app "Отдаёт сообщения и статусы" "WSS"
    edge -> accounts "Подтверждает номер и проверяет сессию"
    edge -> chats "Ведёт чаты и состав"
    edge -> messages "Принимает отправку"
    edge -> delivery "Передаёт ACK, запрашивает историю"
    edge -> attachments "Принимает части файла"
    messages -> chats "Проверяет право отправки и состав"
    messages -> delivery "Передаёт ключи сохранённых доставок"
    chats -> delivery "Отменяет ожидание при выходе участника"
    delivery -> edge "Передаёт события активным сессиям"
    accounts -> data "Хранит аккаунты, устройства и коды"
    chats -> data "Хранит чаты и участия"
    messages -> data "Атомарно сохраняет сообщения, доставки и задания push"
    delivery -> data "Выбирает очередь и фиксирует ACK"
    attachments -> data "Хранит метаданные файлов"
    data -> db "Читает и пишет данные" "JDBC/TLS"
    accounts -> sms "Заказывает отправку кода" "HTTPS"
    attachments -> files "Пишет части и читает файл" "S3 API/HTTPS"
  }
  views {
    systemContext messenger "Context" {
      include *
      autolayout tb
    }
    container messenger "Containers" {
      include *
      autolayout tb
    }
    component api "Components" {
      include *
      autolayout tb
    }
    dynamic messenger "OfflineDelivery" {
      api -> db "Фиксирует доставку и задание push вместе с сообщением"
      worker -> db "Забирает задание push"
      worker -> push "Запрашивает уведомление без текста"
      app -> api "Подключается с действующей сессией"
      api -> db "Выбирает ожидающие доставки по активным участиям"
      api -> app "Передаёт сообщения по номерам внутри чата"
      app -> api "После локального сохранения отправляет ACK"
      api -> db "Условно фиксирует первый ACK и исключает доставку из очереди"
      autolayout lr
    }
    styles {
      element "Person" {
        shape Person
        background #08427B
        color #ffffff
      }
      element "Software System" {
        background #1168BD
        color #ffffff
      }
      element "External" {
        background #6B6B6B
        color #ffffff
      }
      element "Database" {
        shape Cylinder
      }
    }
  }
}
