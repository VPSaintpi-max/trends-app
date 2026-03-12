import '../models/product.dart';

class MockData {
  static List<Product> get products => [
        // ── Temu ─────────────────────────────────────────────────
        Product(
          id: '1',
          title: 'Magnetic Phone Holder for Car',
          description:
              'Ultra-strong magnetic mount that keeps your phone perfectly positioned while driving. '
              'The 360° rotation allows you to view your phone in portrait or landscape mode. '
              'Compatible with all smartphones from 4" to 7". One-hand operation with secure grip. '
              'No-scratch suction base. Quick release button for easy removal.',
          descriptionRu:
              'Сверхмощный магнитный держатель, который надёжно удерживает телефон во время езды. '
              'Поворот на 360° — смотрите в портретном или альбомном режиме как удобно. '
              'Совместим со всеми смартфонами от 4" до 7". Управление одной рукой, крепкое удержание. '
              'Основание на присоске не царапает поверхность. Быстрое снятие одним нажатием.',
          price: 24.99,
          sourceUrl: 'https://temu.com/product/1',
          source: ProductSource.temu,
          images: [
            'https://images.unsplash.com/photo-1586953208448-b95a79798f07?w=800',
            'https://images.unsplash.com/photo-1546868871-7041f2a55e12?w=800',
            'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=800',
            'https://images.unsplash.com/photo-1605464315542-bda3e2f4e605?w=800',
            'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800',
          ],
          videoUrl: null,
          trendScore: 94,
          rating: 4.8,
          scoredAt: DateTime.now(),
        ),
        // ── AliExpress ───────────────────────────────────────────
        Product(
          id: '2',
          title: 'LED Strip Lights 10M RGB',
          description:
              'Transform any room with 16 million vibrant colors at your fingertips. '
              'Control via free smartphone app — set scenes, music sync, or schedules. '
              'Includes remote control for easy access. Strong 3M adhesive backing sticks to any surface. '
              'Cuttable every 3 LEDs for custom lengths. Waterproof rating IP65 for outdoor use. '
              'Includes power adapter and all mounting clips.',
          descriptionRu:
              'Преобразите любую комнату — 16 миллионов ярких цветов у вас под рукой. '
              'Управление через бесплатное приложение: сцены, синхронизация с музыкой, расписание. '
              'В комплекте пульт дистанционного управления. Клейкая основа 3M держится на любой поверхности. '
              'Режется каждые 3 светодиода под нужную длину. Влагозащита IP65 для уличного использования. '
              'В комплекте блок питания и все крепления.',
          price: 19.99,
          sourceUrl: 'https://aliexpress.com/item/2',
          source: ProductSource.aliexpress,
          images: [
            'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800',
            'https://images.unsplash.com/photo-1565814329452-e1efa11c5b89?w=800',
            'https://images.unsplash.com/photo-1549439602-43ebca2327af?w=800',
            'https://images.unsplash.com/photo-1573739022854-abceaeb585dc?w=800',
            'https://images.unsplash.com/photo-1572635196237-14b3f281503f?w=800',
          ],
          videoUrl: null,
          trendScore: 88,
          rating: 4.6,
          scoredAt: DateTime.now(),
        ),
        // ── Amazon ───────────────────────────────────────────────
        Product(
          id: '3',
          title: 'Portable Blender USB Rechargeable',
          description:
              'Make fresh smoothies, protein shakes, and juices anywhere — gym, office, camping. '
              '400ml BPA-free tritan bottle doubles as a drinking cup. '
              '6 high-performance stainless steel blades crush ice, frozen fruit, and nuts in seconds. '
              'USB-C charging — fully charged in 2 hours, makes 15+ blends per charge. '
              'Self-cleaning: add water + soap, blend for 30 seconds. Compact size fits in cup holders.',
          descriptionRu:
              'Свежие смузи, протеиновые коктейли и соки — в зале, офисе или на природе. '
              'Бутылка 400 мл из тритана без BPA служит стаканом. '
              '6 высокопроизводительных лезвий из нержавеющей стали измельчают лёд, замороженные фрукты и орехи за секунды. '
              'Зарядка USB-C — полный заряд за 2 часа, хватает на 15+ порций. '
              'Самоочистка: добавьте воду и мыло, запустите на 30 секунд. Компактный — влезает в подстаканник.',
          price: 34.99,
          sourceUrl: 'https://amazon.com/dp/3',
          source: ProductSource.amazon,
          images: [
            'https://images.unsplash.com/photo-1570222094114-d054a817e56b?w=800',
            'https://images.unsplash.com/photo-1553361371-9b22f78e8b1d?w=800',
            'https://images.unsplash.com/photo-1622483767028-3f66f32aef97?w=800',
            'https://images.unsplash.com/photo-1609501676725-7186f017a4b7?w=800',
            'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=800',
          ],
          videoUrl: null,
          trendScore: 81,
          rating: 4.5,
          scoredAt: DateTime.now(),
        ),
        Product(
          id: '4',
          title: 'Wireless Earbuds Pro Max',
          description:
              'Studio-quality sound with active noise cancellation that blocks out the world. '
              '30-hour total battery (8h earbuds + 22h case). IPX5 waterproof — sweat and rain proof. '
              'Touch controls: tap to play/pause, swipe to change tracks. '
              'Transparency mode lets in ambient sound when needed. '
              'Premium 13mm dynamic drivers deliver deep bass and crisp highs. Includes 3 ear tip sizes.',
          descriptionRu:
              'Звук студийного качества с активным шумоподавлением, которое отсекает весь внешний шум. '
              '30 часов работы (8 ч наушники + 22 ч кейс). Влагозащита IPX5 — пот и дождь не страшны. '
              'Сенсорное управление: нажатие — пауза/воспроизведение, смахивание — смена трека. '
              'Режим прозрачности пропускает звуки окружения когда нужно. '
              'Динамические излучатели 13 мм — глубокие басы и чёткие высокие частоты. 3 размера амбушюров.',
          price: 49.99,
          sourceUrl: 'https://temu.com/product/4',
          source: ProductSource.temu,
          images: [
            'https://images.unsplash.com/photo-1590658268037-6bf12165a8df?w=800',
            'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=800',
            'https://images.unsplash.com/photo-1484704849700-f032a568e944?w=800',
            'https://images.unsplash.com/photo-1524678606370-a47ad25cb82a?w=800',
            'https://images.unsplash.com/photo-1572536147248-ac59a8abfa4b?w=800',
          ],
          videoUrl: null,
          trendScore: 76,
          rating: 4.4,
          scoredAt: DateTime.now(),
        ),
        Product(
          id: '5',
          title: 'Mini Projector 1080P HD',
          description:
              'Turn any wall into a 150-inch cinema screen. Full HD 1080p native resolution with 9500 lumens brightness. '
              'Built-in stereo speakers with Dolby surround sound. '
              'Connect via HDMI, USB, or wirelessly via screen mirroring. '
              '4-hour built-in battery — no outlet needed. Supports Netflix, YouTube, and all streaming apps. '
              'Auto keystone correction and autofocus for instant perfect image.',
          descriptionRu:
              'Превратите любую стену в экран кинотеатра на 150 дюймов. Full HD 1080p, яркость 9500 люмен. '
              'Встроенные стереодинамики с объёмным звуком Dolby. '
              'Подключение через HDMI, USB или беспроводное зеркалирование экрана. '
              'Аккумулятор на 4 часа — розетка не нужна. Поддержка Netflix, YouTube и всех стриминговых сервисов. '
              'Автокоррекция трапеции и автофокус — идеальная картинка мгновенно.',
          price: 89.99,
          sourceUrl: 'https://aliexpress.com/item/5',
          source: ProductSource.aliexpress,
          images: [
            'https://images.unsplash.com/photo-1478720568477-152d9b164e26?w=800',
            'https://images.unsplash.com/photo-1524712245354-2c4e5e7121c0?w=800',
            'https://images.unsplash.com/photo-1536440136628-849c177e76a1?w=800',
            'https://images.unsplash.com/photo-1574375927938-d5a98e8ffe85?w=800',
            'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?w=800',
          ],
          videoUrl: null,
          trendScore: 72,
          rating: 4.3,
          scoredAt: DateTime.now(),
        ),
        Product(
          id: '6',
          title: 'Smart Watch Fitness Tracker',
          description:
              'Your personal health coach on your wrist. Tracks heart rate 24/7, SpO2 blood oxygen, '
              'sleep quality, stress levels, and 100+ sport modes including swimming. '
              '7-day battery life with always-on display option. IP68 waterproof — swim up to 50m deep. '
              'Receive calls, texts, and app notifications. GPS built-in for accurate route tracking. '
              'Compatible with iOS and Android.',
          descriptionRu:
              'Личный тренер по здоровью на запястье. Пульс 24/7, SpO2, качество сна, уровень стресса '
              'и более 100 спортивных режимов включая плавание. '
              '7 дней без зарядки с опцией always-on дисплея. Водозащита IP68 — ныряйте до 50 метров. '
              'Звонки, сообщения и уведомления приложений прямо на часах. Встроенный GPS для точного трекинга маршрутов. '
              'Совместимо с iOS и Android.',
          price: 59.99,
          sourceUrl: 'https://temu.com/product/6',
          source: ProductSource.temu,
          images: [
            'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=800',
            'https://images.unsplash.com/photo-1508685096489-7aacd43bd3b1?w=800',
            'https://images.unsplash.com/photo-1434494878577-86c23bcb06b9?w=800',
            'https://images.unsplash.com/photo-1544117519-31a4b719223d?w=800',
            'https://images.unsplash.com/photo-1575311373937-040b8e1fd5b6?w=800',
          ],
          videoUrl: null,
          trendScore: 65,
          rating: 4.2,
          scoredAt: DateTime.now(),
        ),
        Product(
          id: '7',
          title: 'Aromatherapy Diffuser Wood Grain',
          description:
              'Fill your home with calming essential oil mists. Ultrasonic technology creates a fine, cool mist '
              'that preserves the therapeutic properties of your oils. '
              '7 ambient LED color modes from soft white to vibrant rainbow cycling. '
              'Ultra-quiet operation — perfect for bedroom or office. '
              'Covers up to 300 sq ft. Auto shut-off when water runs out. '
              'Includes 3 essential oil samples: lavender, eucalyptus, and peppermint.',
          descriptionRu:
              'Наполните дом успокаивающим ароматом эфирных масел. Ультразвуковая технология создаёт тонкий '
              'прохладный пар, сохраняя все терапевтические свойства масел. '
              '7 режимов LED-подсветки от мягкого белого до яркой радужной смены. '
              'Работает практически бесшумно — идеально для спальни или офиса. '
              'Покрывает до 28 кв. м. Автовыключение при пустом резервуаре. '
              'В комплекте 3 образца масел: лаванда, эвкалипт и мята.',
          price: 29.99,
          sourceUrl: 'https://amazon.com/dp/7',
          source: ProductSource.amazon,
          images: [
            'https://images.unsplash.com/photo-1602928298849-325cec8771c1?w=800',
            'https://images.unsplash.com/photo-1545295673-0bb9f6c9c0b2?w=800',
            'https://images.unsplash.com/photo-1608571423902-eed4a5ad8108?w=800',
            'https://images.unsplash.com/photo-1572635196237-14b3f281503f?w=800',
            'https://images.unsplash.com/photo-1519681393784-d120267933ba?w=800',
          ],
          videoUrl: null,
          trendScore: 58,
          rating: 4.7,
          scoredAt: DateTime.now(),
        ),
        Product(
          id: '8',
          title: 'Posture Corrector Adjustable',
          description:
              'Stop slouching and eliminate back pain in just 2 weeks. '
              'Scientifically designed to gently pull your shoulders back and align your spine naturally. '
              'Breathable mesh material keeps you cool and comfortable all day. '
              'Fully adjustable straps fit chest sizes 28"-50". Wear under or over clothing. '
              'Recommended by physical therapists. Results visible in 7-14 days of consistent use.',
          descriptionRu:
              'Забудьте о сутулости и боли в спине всего за 2 недели. '
              'Научно разработан для мягкого отведения плеч назад и естественного выравнивания позвоночника. '
              'Дышащий сетчатый материал — комфортно весь день. '
              'Полностью регулируемые лямки подходят для объёма груди 70–130 см. Носится под одеждой или поверх. '
              'Рекомендован физиотерапевтами. Результат заметен через 7–14 дней регулярного ношения.',
          price: 22.99,
          sourceUrl: 'https://temu.com/product/8',
          source: ProductSource.temu,
          images: [
            'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=800',
            'https://images.unsplash.com/photo-1518611012118-696072aa579a?w=800',
            'https://images.unsplash.com/photo-1490645935967-10de6ba17061?w=800',
            'https://images.unsplash.com/photo-1559757148-5c350d0d3c56?w=800',
            'https://images.unsplash.com/photo-1576091160550-2173dba999ef?w=800',
          ],
          videoUrl: null,
          trendScore: 45,
          rating: 4.1,
          scoredAt: DateTime.now(),
        ),
        // ── Wildberries ──────────────────────────────────────────
        Product(
          id: '9',
          title: 'Electric Foot Massager Shiatsu',
          description:
              'Melt away foot pain with deep-kneading shiatsu massage that mimics professional hands. '
              'Built-in heat function (40°C) improves circulation and relaxes muscles faster. '
              '3 intensity levels from gentle relaxation to deep tissue relief. '
              'Fits shoe sizes up to US 12. Removable and washable cover for hygiene. '
              'Auto shut-off after 15 minutes for safety. Perfect for diabetics and plantar fasciitis relief.',
          descriptionRu:
              'Снимите боль в ногах с помощью глубокого массажа шиацу, имитирующего профессиональные руки. '
              'Встроенный подогрев (40°C) улучшает кровообращение и ускоряет расслабление мышц. '
              '3 уровня интенсивности — от лёгкого расслабления до глубокого воздействия. '
              'Подходит для размера обуви до 46. Съёмный чехол для стирки. '
              'Автовыключение через 15 минут. Идеально при диабете и подошвенном фасциите.',
          price: 44.99,
          sourceUrl: 'https://www.wildberries.ru/catalog/9/detail.aspx',
          source: ProductSource.wildberries,
          images: [
            'https://images.unsplash.com/photo-1519823551278-64ac92734fb1?w=800',
            'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?w=800',
            'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?w=800',
            'https://images.unsplash.com/photo-1579722820308-d74e571900a9?w=800',
            'https://images.unsplash.com/photo-1506126613408-eca07ce68773?w=800',
          ],
          videoUrl: null,
          trendScore: 91,
          rating: 4.7,
          scoredAt: DateTime.now(),
        ),
        Product(
          id: '10',
          title: 'Silicone Cooking Utensils Set 12pcs',
          description:
              'The complete kitchen toolkit built to last. All 12 utensils are made from food-grade silicone '
              'heat-resistant up to 480°F — safe on all non-stick cookware without scratching. '
              'Ergonomic stainless steel handles stay cool and provide a firm grip even with wet hands. '
              'Dishwasher safe for effortless cleanup. Set includes: spatula, ladle, whisk, tongs, '
              'pasta server, slotted spoon, basting brush, and more. Hangs on any hook.',
          descriptionRu:
              'Полный кухонный набор на века. Все 12 предметов из пищевого силикона, '
              'выдерживающего до 250°C — не царапает антипригарное покрытие. '
              'Эргономичные ручки из нержавеющей стали не нагреваются и не скользят даже мокрыми руками. '
              'Можно мыть в посудомоечной машине. В наборе: лопатка, половник, венчик, щипцы, '
              'ложка для пасты, шумовка, кисть для смазки и другие. Вешается на любой крючок.',
          price: 27.99,
          sourceUrl: 'https://www.wildberries.ru/catalog/10/detail.aspx',
          source: ProductSource.wildberries,
          images: [
            'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=800',
            'https://images.unsplash.com/photo-1584568694244-14fbdf83bd30?w=800',
            'https://images.unsplash.com/photo-1466637574441-749b8f19452f?w=800',
            'https://images.unsplash.com/photo-1495521821757-a1efb6729352?w=800',
            'https://images.unsplash.com/photo-1507048331197-7d4ac70811cf?w=800',
          ],
          videoUrl: null,
          trendScore: 83,
          rating: 4.6,
          scoredAt: DateTime.now(),
        ),
        Product(
          id: '11',
          title: 'Pet Hair Remover Roller',
          description:
              'Finally — a lint roller that never runs out of sheets. Self-cleaning base removes collected hair '
              'with one click into a sealed compartment for mess-free disposal. '
              'Works on clothes, sofas, car seats, bedding, and carpets. '
              'Flexible head adapts to curved surfaces for thorough coverage. '
              'No sticky tape = no waste, no ongoing cost. Eco-friendly and reusable for life. '
              'Works on all pet breeds — dogs, cats, rabbits.',
          descriptionRu:
              'Наконец — ролик для чистки, который никогда не кончается. Самоочищающаяся база убирает '
              'собранную шерсть одним нажатием в закрытый отсек — никакого беспорядка. '
              'Работает на одежде, диванах, сиденьях автомобиля, постельном белье и коврах. '
              'Гибкая головка огибает изогнутые поверхности для тщательной уборки. '
              'Никакой клейкой ленты — ноль отходов, ноль расходов. Экологично, служит вечно. '
              'Подходит для шерсти всех питомцев — собак, кошек, кроликов.',
          price: 16.99,
          sourceUrl: 'https://www.wildberries.ru/catalog/11/detail.aspx',
          source: ProductSource.wildberries,
          images: [
            'https://images.unsplash.com/photo-1587300003388-59208cc962cb?w=800',
            'https://images.unsplash.com/photo-1548199973-03cce0bbc87b?w=800',
            'https://images.unsplash.com/photo-1450778869180-41d0601e046e?w=800',
            'https://images.unsplash.com/photo-1517423440428-a5a00ad493e8?w=800',
            'https://images.unsplash.com/photo-1537151608828-ea2b11777ee8?w=800',
          ],
          videoUrl: null,
          trendScore: 69,
          rating: 4.5,
          scoredAt: DateTime.now(),
        ),

        // ── TRENDING 2025–2026 ────────────────────────────────────

        Product(
          id: '12',
          title: 'Stanley Quencher Tumbler 40oz',
          description:
              'The most viral water bottle on TikTok — and for good reason. '
              'Double-wall vacuum insulation keeps drinks ice-cold for 2 days or hot for 7 hours. '
              'Leakproof lid with built-in straw rotates 360° — drink from any angle. '
              'Ergonomic comfort-grip handle and slim base fits most car cup holders. '
              'BPA-free food-grade stainless steel. Dishwasher safe. '
              'Available in 50+ colors. Holds ice cubes all day without sweating on the outside.',
          descriptionRu:
              'Самый вирусный термостакан в TikTok — и не зря. '
              'Двойная вакуумная изоляция держит напитки ледяными 2 дня или горячими 7 часов. '
              'Непротекающая крышка со встроенной трубочкой вращается на 360° — пейте с любого угла. '
              'Эргономичная ручка, узкое дно входит в большинство подстаканников. '
              'Пищевая нержавеющая сталь без BPA. Можно мыть в посудомоечной машине. '
              'Доступен в 50+ цветах. Держит лёд весь день — снаружи не потеет.',
          price: 45.00,
          sourceUrl: 'https://amazon.com/dp/stanley-tumbler',
          source: ProductSource.amazon,
          images: [
            'https://images.unsplash.com/photo-1602143407151-7111542de6e8?w=800',
            'https://images.unsplash.com/photo-1564419320461-6870880221ad?w=800',
            'https://images.unsplash.com/photo-1575377427642-087cf684b4ef?w=800',
            'https://images.unsplash.com/photo-1610824352934-c10d87b700cc?w=800',
            'https://images.unsplash.com/photo-1555685812-4b943f1cb0eb?w=800',
          ],
          videoUrl: null,
          trendScore: 98,
          rating: 4.9,
          scoredAt: DateTime.now(),
        ),

        Product(
          id: '13',
          title: 'Mini Massage Gun Deep Tissue',
          description:
              'Professional percussion therapy in your pocket. 6 speed levels up to 3200 RPM '
              'reach deep muscle tissue for instant relief. Whisper-quiet motor — use it at the office without disturbing anyone. '
              '6 interchangeable heads for different muscle groups: ball, fork, flat, bullet, cushion, thumb. '
              'Battery lasts 6 hours on a single charge via USB-C. '
              'Weighs only 500g — fits in your gym bag or purse. '
              'Relieves DOMS, tension headaches, and chronic back pain in minutes.',
          descriptionRu:
              'Профессиональная перкуссионная терапия в кармане. 6 скоростей до 3200 об/мин '
              'проникают в глубокие мышцы для мгновенного снятия боли. Тихий мотор — используйте в офисе. '
              '6 сменных насадок для разных групп мышц: шар, вилка, плоская, пуля, мягкая, большой палец. '
              '6 часов работы от одного заряда через USB-C. '
              'Весит всего 500 г — помещается в спортивную сумку или сумочку. '
              'Убирает крепатуру, напряжение в шее и хроническую боль в спине за минуты.',
          price: 39.99,
          sourceUrl: 'https://temu.com/product/massage-gun',
          source: ProductSource.temu,
          images: [
            'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=800',
            'https://images.unsplash.com/photo-1559757148-5c350d0d3c56?w=800',
            'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?w=800',
            'https://images.unsplash.com/photo-1518611012118-696072aa579a?w=800',
            'https://images.unsplash.com/photo-1576091160550-2173dba999ef?w=800',
          ],
          videoUrl: null,
          trendScore: 96,
          rating: 4.8,
          scoredAt: DateTime.now(),
        ),

        Product(
          id: '14',
          title: 'LED Face Mask Red Light Therapy',
          description:
              'Clinic-grade skincare at home. 7 light wavelengths including red (630nm) for anti-aging, '
              'blue (415nm) for acne, and near-infrared (830nm) for deep tissue healing. '
              'NASA-inspired technology used by dermatologists worldwide. '
              '10-minute daily sessions visibly reduce wrinkles, dark spots, and acne in 4 weeks. '
              'Flexible silicone mask fits all face shapes. Hands-free with wireless remote. '
              'FDA-cleared and clinically tested. Used by 2M+ people worldwide.',
          descriptionRu:
              'Уход за кожей клинического уровня дома. 7 длин волн света: красный (630 нм) — антивозрастной, '
              'синий (415 нм) — против акне, ближний инфракрасный (830 нм) — глубокое восстановление тканей. '
              'Технология NASA, применяемая дерматологами по всему миру. '
              'Сеансы по 10 минут в день: морщины, пятна и акне заметно уменьшаются за 4 недели. '
              'Гибкая силиконовая маска подходит любой форме лица. Беспроводной пульт. '
              'Одобрено FDA, клинически проверено. Используют 2 млн+ человек.',
          price: 79.99,
          sourceUrl: 'https://amazon.com/dp/led-face-mask',
          source: ProductSource.amazon,
          images: [
            'https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?w=800',
            'https://images.unsplash.com/photo-1556228453-efd6c1ff04f6?w=800',
            'https://images.unsplash.com/photo-1512290923902-8a9f81dc236c?w=800',
            'https://images.unsplash.com/photo-1608248597279-f99d160bfcbc?w=800',
            'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=800',
          ],
          videoUrl: null,
          trendScore: 93,
          rating: 4.7,
          scoredAt: DateTime.now(),
        ),

        Product(
          id: '15',
          title: '3-in-1 Wireless Charging Station',
          description:
              'One pad to charge everything simultaneously. Place your iPhone, AirPods, and Apple Watch '
              '— all charging at once at maximum speed. Compatible with all Qi-enabled devices. '
              '15W fast charging for Samsung, 7.5W optimized for iPhone. '
              'Smart chip prevents overheating and overcharging. '
              'Minimalist design in premium aluminum — looks great on any desk or nightstand. '
              'Integrated cable management. LED status indicator. No more cable chaos.',
          descriptionRu:
              'Один коврик заряжает всё одновременно. Положите iPhone, AirPods и Apple Watch — '
              'все заряжаются сразу на максимальной скорости. Совместим со всеми Qi-устройствами. '
              'Быстрая зарядка 15 Вт для Samsung, 7,5 Вт оптимизировано для iPhone. '
              'Умный чип предотвращает перегрев и перезарядку. '
              'Минималистичный дизайн из Premium алюминия — украсит любой стол или тумбочку. '
              'Встроенное управление кабелями. LED-индикатор статуса. Забудьте о хаосе из проводов.',
          price: 35.99,
          sourceUrl: 'https://aliexpress.com/item/wireless-charger',
          source: ProductSource.aliexpress,
          images: [
            'https://images.unsplash.com/photo-1608270586620-248524c67de9?w=800',
            'https://images.unsplash.com/photo-1583394293279-0e3f2ef77e23?w=800',
            'https://images.unsplash.com/photo-1601784551446-20c9e07cdbdb?w=800',
            'https://images.unsplash.com/photo-1587170156-e4e4c6946509?w=800',
            'https://images.unsplash.com/photo-1617997455403-41f333d44d5b?w=800',
          ],
          videoUrl: null,
          trendScore: 89,
          rating: 4.6,
          scoredAt: DateTime.now(),
        ),

        Product(
          id: '16',
          title: 'Portable Car Vacuum Cleaner',
          description:
              'The last car vacuum you will ever need. 18000Pa suction power — stronger than most home vacuums. '
              'HEPA filter captures 99.97% of particles including pet hair, dust mites, and allergens. '
              'Cordless with 30-minute battery life, charges fully in 2.5 hours via USB-C. '
              'Includes 5 attachments: crevice tool, brush, flat nozzle, flexible hose, and LED light nozzle. '
              'Wet and dry function — picks up spills too. '
              'Compact design fits in glove compartment.',
          descriptionRu:
              'Последний автопылесос, который вам понадобится. Мощность всасывания 18000 Па — '
              'сильнее большинства домашних пылесосов. '
              'HEPA-фильтр улавливает 99,97% частиц включая шерсть, клещей и аллергены. '
              'Беспроводной — 30 минут работы, заряжается за 2,5 часа через USB-C. '
              '5 насадок в комплекте: щелевая, щётка, плоская, гибкий шланг, насадка с LED. '
              'Сухая и влажная уборка — справляется с разлитыми жидкостями. '
              'Компактный дизайн помещается в бардачок.',
          price: 32.99,
          sourceUrl: 'https://temu.com/product/car-vacuum',
          source: ProductSource.temu,
          images: [
            'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800',
            'https://images.unsplash.com/photo-1494976388531-d1058494cdd8?w=800',
            'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?w=800',
            'https://images.unsplash.com/photo-1580273916550-e323be2ae537?w=800',
            'https://images.unsplash.com/photo-1502877338535-766e1452684a?w=800',
          ],
          videoUrl: null,
          trendScore: 87,
          rating: 4.5,
          scoredAt: DateTime.now(),
        ),

        Product(
          id: '17',
          title: 'Ice Roller + Gua Sha Facial Set',
          description:
              'The TikTok beauty duo that millions swear by. '
              'Ice roller instantly depuffs under-eyes, shrinks pores, and soothes redness. '
              'Use after skincare to lock in serums and boost absorption. '
              'Rose quartz gua sha sculpts facial contours, reduces jaw tension, and drains lymph nodes. '
              'Both made from 100% natural rose quartz — stays cool for 15+ minutes. '
              'Includes velvet storage pouch and instructional guide. '
              'Dermatologist recommended for all skin types including sensitive.',
          descriptionRu:
              'Бьюти-дуэт из TikTok, которому доверяют миллионы. '
              'Ледяной роллер мгновенно убирает отёки под глазами, сужает поры и успокаивает покраснения. '
              'Используйте после ухода чтобы зафиксировать сывороток и улучшить впитывание. '
              'Гуаша из розового кварца моделирует контуры лица, снимает напряжение в челюсти, дренирует лимфу. '
              'Оба из 100% натурального розового кварца — остаются холодными 15+ минут. '
              'Бархатный чехол для хранения и инструкция в комплекте. '
              'Рекомендовано дерматологами для всех типов кожи включая чувствительную.',
          price: 18.99,
          sourceUrl: 'https://aliexpress.com/item/ice-roller-gua-sha',
          source: ProductSource.aliexpress,
          images: [
            'https://images.unsplash.com/photo-1556228453-efd6c1ff04f6?w=800',
            'https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?w=800',
            'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=800',
            'https://images.unsplash.com/photo-1512290923902-8a9f81dc236c?w=800',
            'https://images.unsplash.com/photo-1596755389378-c31d21fd1273?w=800',
          ],
          videoUrl: null,
          trendScore: 92,
          rating: 4.8,
          scoredAt: DateTime.now(),
        ),

        Product(
          id: '18',
          title: 'Blue Light Blocking Glasses',
          description:
              'Protect your eyes from 8+ hours of screen exposure. '
              'Filters 99% of harmful blue light wavelengths (380–500nm) that cause eye strain, headaches, and disrupted sleep. '
              'Crystal-clear lenses with zero color distortion — everything looks exactly the same, just without the strain. '
              'Lightweight TR90 frame weighs only 15g. Flexible hinges resist bending. '
              'Anti-reflective, anti-scratch, anti-UV400 coating. '
              'Unisex design fits most face shapes. Sleep better, focus longer, feel less tired.',
          descriptionRu:
              'Защитите глаза от 8+ часов перед экраном. '
              'Фильтрует 99% вредного синего света (380–500 нм), вызывающего усталость, головную боль и нарушение сна. '
              'Кристально чистые линзы без искажения цвета — всё выглядит так же, только без напряжения. '
              'Лёгкая оправа TR90 весит всего 15 г. Гибкие петли не ломаются. '
              'Антибликовое, антицарапинное, антиультрафиолетовое покрытие UV400. '
              'Унисекс дизайн подходит большинству форм лица. Лучший сон, долгая концентрация, меньше усталости.',
          price: 21.99,
          sourceUrl: 'https://amazon.com/dp/blue-light-glasses',
          source: ProductSource.amazon,
          images: [
            'https://images.unsplash.com/photo-1574258495973-f010dfbb5371?w=800',
            'https://images.unsplash.com/photo-1508296695146-257a814070b4?w=800',
            'https://images.unsplash.com/photo-1572635196237-14b3f281503f?w=800',
            'https://images.unsplash.com/photo-1547949003-9792a18a2601?w=800',
            'https://images.unsplash.com/photo-1600003014755-ba31aa59c4b6?w=800',
          ],
          videoUrl: null,
          trendScore: 85,
          rating: 4.6,
          scoredAt: DateTime.now(),
        ),

        Product(
          id: '19',
          title: 'Mini Air Purifier Desktop',
          description:
              'Breathe cleaner air at your desk, bedroom, or car. '
              '3-stage HEPA filtration removes 99.97% of smoke, dust, pollen, pet dander, and VOCs. '
              'Ultra-quiet at only 25dB — quieter than a whisper. Run it while sleeping. '
              'Covers 215 sq ft in 30 minutes. CADR rating 120 m³/h. '
              'Touch control with 3 fan speeds and sleep mode. '
              'Filter indicator tells you exactly when to replace. Aromatherapy pad included. '
              'USB powered — works anywhere there is a port.',
          descriptionRu:
              'Дышите чище на рабочем столе, в спальне или машине. '
              '3-ступенчатая HEPA-фильтрация убирает 99,97% дыма, пыли, пыльцы, шерсти и ЛОС. '
              'Ультратихий — всего 25 дБ, тише шёпота. Работайте пока спите. '
              'Очищает 20 кв. м за 30 минут. Производительность CADR 120 куб.м/ч. '
              'Сенсорное управление: 3 скорости и ночной режим. '
              'Индикатор фильтра точно скажет когда менять. Ароматерапевтическая подушечка в комплекте. '
              'Питание от USB — работает везде где есть порт.',
          price: 26.99,
          sourceUrl: 'https://temu.com/product/air-purifier',
          source: ProductSource.temu,
          images: [
            'https://images.unsplash.com/photo-1585771724684-38269d6639fd?w=800',
            'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800',
            'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=800',
            'https://images.unsplash.com/photo-1567016432779-094069958ea5?w=800',
            'https://images.unsplash.com/photo-1600585154526-990dced4db0d?w=800',
          ],
          videoUrl: null,
          trendScore: 82,
          rating: 4.5,
          scoredAt: DateTime.now(),
        ),
      ];

  static Product getById(String id) =>
      products.firstWhere((p) => p.id == id, orElse: () => products.first);
}
