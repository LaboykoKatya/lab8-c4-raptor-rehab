workspace "ІС реабілітаційного центру хижих птахів" "Модель C4 інформаційної системи управління реабілітаційним центром хижих птахів з протезуванням (ЛР № 8)" {
    !impliedRelationships false
    model {
        // Особи - основні актори ЛР № 6
        vet = person "Ветеринар" "Реєструє птахів, фіксує огляди, фіксує рішення комісії, переглядає прогноз готовності"
        engineer = person "Інженер-протезист" "Створює моделі й версії протеза, фіксує примірки"
        rehab = person "Реабілітолог" "Реєструє тренування й польотні тести, оцінює адаптацію"
        storekeeper = person "Комірник" "Веде облік партій матеріалів"
        admin = person "Адміністратор" "Керує обліковими записами, переглядає зведену статистику"
        director = person "Керівник центру" "Переглядає зведену статистику центру, формує звіт для природоохоронного органу"
        authority = person "Природоохоронний орган" "Отримує звіт про рішення щодо птаха (ST-07)" "External"
        // Зовнішні системи - другорядний актор ЛР № 6 та поштовий сервіс
        scan3d = softwareSystem "Сервіс 3D-сканування" "Повертає 3D-модель протеза за параметрами травми (ES-01)" "External"
        mail = softwareSystem "Поштовий сервіс" "Доставляє електронні листи: сповіщення та звіти" "External"
        rrc = softwareSystem "ІС реабілітаційного центру" "Облік птахів, протезів, адаптації, матеріалів, прогнозів і рішень щодо птахів" {
            web = container "Веб-застосунок" "Адаптивний інтерфейс для всіх ролей працівників центру" "TypeScript, Vue.js (SPA)" "Browser"
            api = container "Серверний API" "Логіка прецедентів, автентифікація та розмежування доступу за ролями" "Python, Django REST Framework" {
                group "Шар представлення" {
                    authFilter = component "Фільтр автентифікації" "Перевіряє сесію та роль працівника (UC-01, FR-16, QR-03)" "Django middleware"
                    prosthesisCtl = component "Контролер протезів" "Запити щодо моделей і версій протеза (UC-05, UC-06, UC-08)" "DRF ViewSet"
                    adaptCtl = component "Контролер адаптації" "Запити щодо примірок, тренувань і польотних тестів (UC-07, UC-10 - UC-12)" "DRF ViewSet"
                    decisionCtl = component "Контролер рішень" "Запити щодо прогнозу, фінального рішення та звіту (UC-13 - UC-15)" "DRF ViewSet"
                    registryCtl = component "Контролер обліку" "Запити щодо птахів, оглядів, матеріалів, облікових записів і статистики (UC-02 - UC-04, UC-09, UC-16, UC-17)" "DRF ViewSet"
                }
                group "Шар застосунку й домену" {
                    versionMgr = component "Керування версіями" "Передає параметри травми до 3D-сервісу, зберігає посилання на модель (UC-06)" "Python-модуль"
                    adaptMgr = component "Керування адаптацією" "Перевіряє й реєструє польотні тести, формує хронологію (UC-11, UC-12)" "Python-модуль"
                    decisionMgr = component "Керування рішеннями" "Відкриває випадок, фіксує рішення комісії, формує звіт (UC-14, UC-15)" "Python-модуль"
                    registryMgr = component "Керування обліком" "Реєструє птахів, огляди й партії матеріалів, веде облікові записи, рахує статистику" "Python-модуль"
                    forecastSvc = component "Сервіс прогнозування" "Формує прогноз готовності птаха за польотними тестами (UC-13, FR-12)" "Python-модуль, scikit-learn"
                }
                group "Шар інфраструктури" {
                    repos = component "Репозиторії MySQL" "Реалізують ІРепозиторійПтахів, ІРепозиторійВерсійПротеза, ІРепозиторійПрогнозів (патерн Repository)" "Django ORM"
                    adapter3d = component "Адаптер 3D-сервісу" "Реалізує І3DСервіс: перетворює параметри травми у формат постачальника (патерн Adapter)" "Python, requests"
                    mailAdapter = component "Адаптер пошти" "Реалізує ІПоштовийСервіс: надсилає звіт електронним листом (патерн Adapter)" "Python, smtplib"
                }
            }
            scheduler = container "Фоновий планувальник" "Щоденне резервне копіювання БД і перевірка запасів та термінів придатності матеріалів" "Python, APScheduler (фоновий процес)"
            db = container "База даних raptor_rehab" "12 таблиць ЛР № 4: птахи, огляди, версії протезів, журнал адаптації, матеріали, прогнози, рішення, користувачі" "MySQL 8" "Database"
            backup = container "Сховище резервних копій" "Щоденні зашифровані копії бази даних" "S3-сумісне об'єктне сховище" "Storage"
        }
        // Рівень 1 - системний контекст (без технологій)
        vet -> rrc "Реєструє птахів і огляди, фіксує рішення комісії, переглядає прогноз"
        engineer -> rrc "Веде версії протезів і примірки"
        rehab -> rrc "Фіксує тренування й польотні тести"
        storekeeper -> rrc "Веде облік партій матеріалів"
        admin -> rrc "Керує обліковими записами, переглядає зведену статистику"
        director -> rrc "Переглядає зведену статистику, формує звіт"
        rrc -> scan3d "Передає параметри травми й отримує 3D-модель протеза"
        rrc -> mail "Надсилає сповіщення й звіти"
        mail -> storekeeper "Доставляє сповіщення про нестачу матеріалів"
        mail -> authority "Доставляє звіт про рішення щодо птаха"
        // Рівень 2 - контейнери
        vet -> web "Реєструє птахів і огляди, фіксує рішення комісії, переглядає прогноз" "HTTPS"
        engineer -> web "Веде версії протезів і примірки" "HTTPS"
        rehab -> web "Фіксує тренування й польотні тести" "HTTPS"
        web -> rehab "Показує підтвердження та хронологію адаптації" "HTTPS"
        storekeeper -> web "Веде облік партій матеріалів" "HTTPS"
        admin -> web "Керує записами, переглядає зведену статистику" "HTTPS"
        director -> web "Переглядає зведену статистику, формує звіт" "HTTPS"
        web -> api "Викликає REST API з токеном сесії" "JSON/HTTPS"
        api -> db "Читає й записує дані" "SQL/TCP"
        api -> scan3d "Передає параметри травми, отримує посилання на 3D-модель" "JSON/HTTPS"
        api -> mail "Надсилає звіт для природоохоронного органу" "SMTP/TLS"
        scheduler -> db "Читає залишки й терміни придатності, створює дамп БД" "SQL/TCP"
        scheduler -> backup "Зберігає щоденну резервну копію" "S3 API/HTTPS"
        scheduler -> mail "Надсилає сповіщення про нестачу матеріалів" "SMTP/TLS"
        // Рівень 3 - компоненти серверного API
        web -> authFilter "Надсилає запити з токеном сесії" "JSON/HTTPS"
        authFilter -> prosthesisCtl "Передає перевірений запит"
        authFilter -> adaptCtl "Передає перевірений запит"
        authFilter -> decisionCtl "Передає перевірений запит"
        authFilter -> registryCtl "Передає перевірений запит"
        prosthesisCtl -> versionMgr "Викликає передачу параметрів"
        adaptCtl -> adaptMgr "Викликає реєстрацію тесту"
        decisionCtl -> decisionMgr "Викликає фіксацію рішення й звіт"
        registryCtl -> registryMgr "Викликає облікові операції"
        decisionMgr -> forecastSvc "Запитує прогноз готовності"
        versionMgr -> repos "Читає й зберігає версію протеза"
        adaptMgr -> repos "Читає версію, зберігає польотний тест"
        decisionMgr -> repos "Читає й зберігає птаха з рішенням"
        forecastSvc -> repos "Читає тести, зберігає прогноз"
        registryMgr -> repos "Читає й зберігає облікові дані"
        versionMgr -> adapter3d "Замовляє 3D-модель через І3DСервіс"
        decisionMgr -> mailAdapter "Передає звіт через ІПоштовийСервіс"
        repos -> db "Читає й записує дані" "SQL/TCP"
        adapter3d -> scan3d "Передає параметри травми" "JSON/HTTPS"
        mailAdapter -> mail "Надсилає звіт" "SMTP/TLS"
        // Розгортання
        prod = deploymentEnvironment "Production" {
            deploymentNode "Робоче місце працівника" "" "ПК або планшет, веб-браузер" {
                webInst = containerInstance web
            }
            deploymentNode "Хмарний провайдер" "" "Дата-центр в Україні" {
                deploymentNode "Віртуальний сервер" "" "Ubuntu Server 24.04 LTS, Docker Engine" {
                    proxy = infrastructureNode "Зворотний проксі" "TLS, роздача файлів SPA, маршрутизація /api" "nginx"
                    apiInst = containerInstance api
                    schedulerInst = containerInstance scheduler
                    deploymentNode "СКБД" "" "MySQL 8 Community Server (Docker-контейнер)" {
                        dbInst = containerInstance db
                    }
                }
                deploymentNode "Об'єктне сховище" "" "S3-сумісне сховище, окремий регіон" {
                    backupInst = containerInstance backup
                }
            }
            webInst -> proxy "Завантажує SPA й надсилає запити до API" "HTTPS, порт 443"
            proxy -> apiInst "Передає запити до API" "HTTP, порт 8000"
        }
    }
    views {
        systemContext rrc "Context" "Діаграма системного контексту ІС реабілітаційного центру" {
            include *
            include authority
            autoLayout tb
        }
        container rrc "Containers" "Діаграма контейнерів ІС реабілітаційного центру" {
            include *
            exclude relationship==mail->storekeeper
            exclude relationship==web->rehab
            autoLayout tb
        }
        component api "Components" "Діаграма компонентів контейнера Серверний API" {
            include *
            autoLayout tb
        }
        dynamic rrc "UC11" "Динамічна діаграма UC-11 «Зафіксувати результати польотного тесту»" {
            rehab -> web "Обирає птаха й відкриває форму польотного тесту"
            web -> api "Запитує версію протеза в адаптації"
            api -> db "Читає версію протеза зі статусом «в адаптації»"
            rehab -> web "Вводить висоту, тривалість і стабільність польоту"
            web -> api "Надсилає результати тесту на перевірку й реєстрацію"
            api -> db "Зберігає польотний тест (flight_test)"
            api -> db "Читає хронологію адаптації версії протеза"
            web -> rehab "Показує підтвердження й хронологію адаптації"
            autoLayout lr
        }
        deployment rrc prod "Deployment" "Діаграма розгортання, середовище Production" {
            include *
            exclude relationship==webInst->apiInst
            autoLayout lr
        }
        styles {
            element "Element" {
                color #ffffff
            }
            element "Person" {
                shape Person
                background #08427b
            }
            element "Software System" {
                background #1168bd
            }
            element "External" {
                background #8b8b8b
            }
            element "Container" {
                background #438dd5
            }
            element "Browser" {
                shape WebBrowser
            }
            element "Database" {
                shape Cylinder
            }
            element "Storage" {
                shape Folder
            }
            element "Component" {
                background #b7d6f4
                color #000000
            }
            element "Deployment Node" {
                color #000000
            }
            element "Infrastructure Node" {
                background #e5e5e5
                color #000000
            }
            relationship "Relationship" {
                style dashed
            }
        }
    }
}
