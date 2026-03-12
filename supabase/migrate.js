// node supabase/migrate.js
const path = require('path');
try { require(path.resolve(__dirname, '../backend/node_modules/dotenv')).config({ path: path.resolve(__dirname, '../backend/.env') }); } catch(_){}

const { createClient } = require(path.resolve(__dirname, '../backend/node_modules/@supabase/supabase-js'));
const fs = require('fs');

const SUPABASE_URL = 'https://cbgdomihknluxwqskeqk.supabase.co';
const SERVICE_KEY  = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNiZ2RvbWloa25sdXh3cXNrZXFrIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc3MzI0ODU4NywiZXhwIjoyMDg4ODI0NTg3fQ.QFU-1pMOxh4owATsdcLG5qUt5mNrehJh85NNxNFASPY';

const supabase = createClient(SUPABASE_URL, SERVICE_KEY, {
  auth: { persistSession: false }
});

// Run DDL via Supabase Management API
async function runSQL(sql, label) {
  console.log(`▶  ${label}...`);
  const res = await fetch(`https://api.supabase.com/v1/projects/cbgdomihknluxwqskeqk/database/query`, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${SERVICE_KEY}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ query: sql }),
  });
  const text = await res.text();
  if (res.ok) {
    console.log(`✅ ${label} — done`);
    return true;
  } else {
    console.log(`⚠  ${label} — ${res.status}: ${text.slice(0, 150)}`);
    return false;
  }
}

async function seedProducts() {
  console.log('\n▶  Seeding 100 products via Supabase client...');

  const seedPath = path.resolve(__dirname, 'seed_products.sql');
  if (!fs.existsSync(seedPath)) {
    console.log('⏳ seed_products.sql not ready yet — run again later');
    return;
  }

  // Insert products using supabase-js
  const products = generateProducts();
  const { error } = await supabase.from('products').upsert(products);
  if (error) {
    console.log('❌ Seed error:', error.message);
  } else {
    console.log(`✅ Inserted ${products.length} products`);
  }
}

function generateProducts() {
  const sources = ['temu', 'aliexpress', 'amazon', 'wildberries'];
  const now = new Date().toISOString();
  const today = new Date().toISOString().split('T')[0];

  const items = [
    // Tech & Smart Home
    { title: 'Smart Plug Energy Monitor WiFi', description: 'Monitor and control your devices remotely. Tracks real-time energy consumption and sets schedules via app. Compatible with Alexa and Google Home.', description_ru: 'Контролируйте устройства удалённо. Отслеживает потребление энергии и устанавливает расписание через приложение.', price: 18.99, score: 62, rating: 4.4, src: 'temu', img: 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800' },
    { title: 'Under-Desk Cable Management Kit', description: 'Hide all cables under your desk with this complete organizer kit. Includes tray, clips, and cable sleeves for a clean workspace.', description_ru: 'Спрячьте все кабели под стол с этим полным набором. В комплекте лоток, клипсы и чехлы для кабелей.', price: 22.99, score: 58, rating: 4.5, src: 'aliexpress', img: 'https://images.unsplash.com/photo-1593642632559-0c6d3fc62b89?w=800' },
    { title: 'NFC Tags Stickers 30-Pack', description: 'Automate your phone with one tap. Program NFC tags to trigger actions like WiFi, Bluetooth, apps, and shortcuts instantly.', description_ru: 'Автоматизируйте телефон одним касанием. Программируйте метки для запуска WiFi, Bluetooth, приложений.', price: 12.99, score: 65, rating: 4.3, src: 'aliexpress', img: 'https://images.unsplash.com/photo-1512428559087-560fa5ceab42?w=800' },
    { title: 'MagSafe Magnetic Phone Wallet', description: 'Ultra-slim card holder that magnetically attaches to your iPhone. Holds 3 cards. Works with MagSafe charging.', description_ru: 'Ультратонкий держатель карт, который магнитно крепится к iPhone. Держит 3 карты. Работает с MagSafe.', price: 15.99, score: 70, rating: 4.6, src: 'temu', img: 'https://images.unsplash.com/photo-1601784551446-20c9e07cdbdb?w=800' },
    { title: 'USB-C Hub 10-in-1 Docking Station', description: '10 ports in one compact hub. HDMI 4K, 3x USB-A, 2x USB-C, SD card, Ethernet, and 100W PD charging. Plug and play.', description_ru: '10 портов в одном компактном хабе. HDMI 4K, 3xUSB-A, 2xUSB-C, SD карта, Ethernet и зарядка 100W.', price: 39.99, score: 63, rating: 4.5, src: 'amazon', img: 'https://images.unsplash.com/photo-1608270586620-248524c67de9?w=800' },
    { title: 'Smart Color LED Bulb E27 WiFi', description: 'Transform any room with 16 million colors. Control via app, voice, or schedule. Works with Alexa, Google, Siri.', description_ru: 'Преобразите любую комнату с 16 миллионами цветов. Управление через приложение, голос или расписание.', price: 14.99, score: 55, rating: 4.3, src: 'temu', img: 'https://images.unsplash.com/photo-1565814329452-e1efa11c5b89?w=800' },
    { title: 'Fingerprint Padlock Smart', description: 'Unlock in 0.5 seconds with your fingerprint. Stores up to 10 fingerprints. USB-C rechargeable, waterproof IP65.', description_ru: 'Разблокировка за 0.5 секунды по отпечатку пальца. Хранит 10 отпечатков. Зарядка USB-C, защита IP65.', price: 28.99, score: 72, rating: 4.4, src: 'amazon', img: 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800' },
    { title: 'Portable Monitor 15.6" USB-C', description: 'Extend your screen anywhere. Full HD IPS display with USB-C and HDMI. Touch screen. Works with laptop, phone, Switch.', description_ru: 'Расширьте экран куда угодно. Full HD IPS с USB-C и HDMI. Сенсорный экран. Работает с ноутбуком, телефоном.', price: 149.99, score: 74, rating: 4.5, src: 'aliexpress', img: 'https://images.unsplash.com/photo-1527443224154-c4a573d5e615?w=800' },
    { title: 'Laptop Stand Adjustable Aluminum', description: 'Raise your screen to eye level. 6 height settings, folds flat for travel. Supports laptops up to 17 inches.', description_ru: 'Поднимите экран на уровень глаз. 6 положений высоты, складывается плоско. Поддерживает ноутбуки до 17 дюймов.', price: 32.99, score: 69, rating: 4.6, src: 'amazon', img: 'https://images.unsplash.com/photo-1593642632559-0c6d3fc62b89?w=800' },
    { title: 'Retractable USB-C Cable 3-in-1', description: 'One cable for all devices. USB-C, Lightning, and Micro-USB tips. Auto-retracts to prevent tangles. 3A fast charging.', description_ru: 'Один кабель для всех устройств. USB-C, Lightning и Micro-USB. Автоматически убирается. Быстрая зарядка 3A.', price: 16.99, score: 66, rating: 4.4, src: 'temu', img: 'https://images.unsplash.com/photo-1583394293279-0e3f2ef77e23?w=800' },

    // Health & Wellness
    { title: 'Magnesium Glycinate Gummies 60ct', description: 'Improve sleep, reduce stress, and ease muscle cramps. High absorption magnesium glycinate in a delicious raspberry flavor.', description_ru: 'Улучшите сон, снизьте стресс и снимите судороги мышц. Магний глицинат с высоким всасыванием, вкус малины.', price: 24.99, score: 71, rating: 4.6, src: 'amazon', img: 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=800' },
    { title: 'Acupressure Mat & Pillow Set', description: 'Relieve back pain and tension in 20 minutes. 6210 acupressure points stimulate circulation and release endorphins naturally.', description_ru: 'Снимите боль в спине и напряжение за 20 минут. 6210 точек акупрессуры стимулируют кровообращение и выброс эндорфинов.', price: 29.99, score: 67, rating: 4.5, src: 'aliexpress', img: 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?w=800' },
    { title: 'Red Light Therapy Wand Handheld', description: 'Clinic-grade 660nm and 850nm red light therapy at home. Reduces wrinkles, joint pain, and speeds muscle recovery.', description_ru: 'Красная светотерапия клинического уровня 660нм и 850нм дома. Уменьшает морщины, боль в суставах, ускоряет восстановление.', price: 44.99, score: 73, rating: 4.5, src: 'amazon', img: 'https://images.unsplash.com/photo-1576091160550-2173dba999ef?w=800' },
    { title: 'Electric Scalp Massager Silicone', description: 'Stimulate hair growth and melt away headaches. Waterproof silicone head cleanses scalp while massaging. Use in shower.', description_ru: 'Стимулируйте рост волос и избавьтесь от головной боли. Силиконовая голова очищает кожу головы во время массажа.', price: 19.99, score: 76, rating: 4.7, src: 'temu', img: 'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=800' },
    { title: 'Compression Socks Travel 3-Pack', description: 'Prevent swollen feet on long flights. Medical-grade 20-30 mmHg compression. Moisture-wicking merino blend.', description_ru: 'Предотвратите отёк ног в длительных перелётах. Медицинская компрессия 20-30 мм рт.ст. Влагоотводящая смесь мериноса.', price: 21.99, score: 58, rating: 4.4, src: 'amazon', img: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=800' },
    { title: 'Sleep Mask with Bluetooth Headphones', description: 'Block light and enjoy music for perfect sleep. Ultra-thin speakers. 10-hour battery. Machine washable.', description_ru: 'Блокируйте свет и слушайте музыку для идеального сна. Ультратонкие динамики. 10 часов работы. Стирается в машине.', price: 34.99, score: 70, rating: 4.5, src: 'aliexpress', img: 'https://images.unsplash.com/photo-1531306728370-e2ebd9d7bb99?w=800' },
    { title: 'Mouth Tape for Sleep 60-Pack', description: 'Breathe through your nose for deeper sleep. Reduces snoring, dry mouth, and improves oxygen intake during sleep.', description_ru: 'Дышите носом для более глубокого сна. Снижает храп, сухость во рту и улучшает поглощение кислорода.', price: 12.99, score: 78, rating: 4.4, src: 'amazon', img: 'https://images.unsplash.com/photo-1540555700478-4be289fbecef?w=800' },
    { title: 'Eye Massager Heat & Vibration', description: 'Relieve eye strain and headaches in 15 minutes. Heated air pressure massage with vibration. Foldable for travel.', description_ru: 'Снимите усталость глаз и головную боль за 15 минут. Нагрев с воздушным давлением и вибрацией. Складной для поездок.', price: 38.99, score: 75, rating: 4.6, src: 'temu', img: 'https://images.unsplash.com/photo-1559757148-5c350d0d3c56?w=800' },
    { title: 'Nasal Breathing Strips 50-Pack', description: 'Open your nasal passages instantly. Drug-free strips lift nostrils to increase airflow by 31%. Better sleep and performance.', description_ru: 'Мгновенно откройте носовые проходы. Без лекарств — полоски поднимают ноздри и увеличивают поток воздуха на 31%.', price: 9.99, score: 54, rating: 4.3, src: 'amazon', img: 'https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?w=800' },
    { title: 'Wrist Blood Pressure Monitor', description: 'Hospital-accurate readings in 30 seconds. Large backlit display. Stores 120 readings. Irregular heartbeat detection.', description_ru: 'Показания как в больнице за 30 секунд. Большой подсвеченный дисплей. Хранит 120 измерений. Обнаружение аритмии.', price: 42.99, score: 72, rating: 4.5, src: 'amazon', img: 'https://images.unsplash.com/photo-1576091160550-2173dba999ef?w=800' },
    { title: 'Collagen Peptides Powder 500g', description: 'Unflavored grass-fed collagen for skin, joints, and hair. Dissolves in any drink. 20g protein per serving. 25 servings.', description_ru: 'Нейтральный коллаген из травяного откорма для кожи, суставов и волос. Растворяется в любом напитке. 20г белка.', price: 34.99, score: 68, rating: 4.6, src: 'amazon', img: 'https://images.unsplash.com/photo-1594736797933-d0501ba2fe65?w=800' },
    { title: 'Resistance Bands Set 5 Levels', description: 'Full body workout at home or gym. 5 resistance levels from 10-50 lbs. Anti-snap latex. Includes door anchor and handles.', description_ru: 'Тренировка всего тела дома или в зале. 5 уровней сопротивления 5-22 кг. Антиразрыв латекс. Включает дверной якорь.', price: 23.99, score: 63, rating: 4.5, src: 'temu', img: 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=800' },
    { title: 'Biotin Gummies Hair Growth 60ct', description: '10000mcg biotin with collagen and vitamins. Strengthen hair, nails, and skin. Results visible in 4-6 weeks.', description_ru: '10000 мкг биотина с коллагеном и витаминами. Укрепляет волосы, ногти и кожу. Результат через 4-6 недель.', price: 19.99, score: 66, rating: 4.5, src: 'amazon', img: 'https://images.unsplash.com/photo-1512290923902-8a9f81dc236c?w=800' },
    { title: 'Vitamin D3+K2 Drops 50ml', description: 'Optimal vitamin D3 with K2 for calcium absorption. 1000 IU per drop. Easy dropper bottle. Supports immunity and bones.', description_ru: 'Оптимальный витамин D3 с K2 для усвоения кальция. 1000 МЕ на каплю. Удобная пипетка. Поддерживает иммунитет.', price: 17.99, score: 60, rating: 4.6, src: 'amazon', img: 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=800' },
    { title: 'Creatine Monohydrate Powder 500g', description: 'Pure micronized creatine for strength and muscle gains. Mixes completely clear. 100 servings. Third-party tested.', description_ru: 'Чистый микронизированный креатин для силы и роста мышц. Полностью прозрачно растворяется. 100 порций.', price: 28.99, score: 74, rating: 4.7, src: 'amazon', img: 'https://images.unsplash.com/photo-1540206395-68808572332f?w=800' },

    // Beauty & Skincare
    { title: 'Retinol Serum 2.5% + Hyaluronic Acid', description: 'Reduce fine lines and hyperpigmentation in 4 weeks. Encapsulated retinol for slow release. Suitable for sensitive skin.', description_ru: 'Уменьшите морщины и пигментацию за 4 недели. Инкапсулированный ретинол с медленным высвобождением. Для чувствительной кожи.', price: 18.99, score: 71, rating: 4.6, src: 'amazon', img: 'https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?w=800' },
    { title: 'Dermaplaning Tool Facial Razor', description: 'Remove peach fuzz and dead skin for instant glow. Professional-grade stainless steel blade. Painless and safe.', description_ru: 'Удалите пушок и мёртвые клетки для мгновенного сияния. Лезвие из нержавеющей стали. Безболезненно и безопасно.', price: 14.99, score: 66, rating: 4.5, src: 'temu', img: 'https://images.unsplash.com/photo-1556228453-efd6c1ff04f6?w=800' },
    { title: 'Niacinamide 10% + Zinc Serum 30ml', description: 'Minimize pores and control oil production. Reduces blemishes and brightens skin tone in 2 weeks.', description_ru: 'Уменьшает поры и контролирует жирность. Снижает покраснения и осветляет тон кожи за 2 недели.', price: 12.99, score: 73, rating: 4.7, src: 'amazon', img: 'https://images.unsplash.com/photo-1596755389378-c31d21fd1273?w=800' },
    { title: 'Mineral Tinted Sunscreen SPF50', description: 'Lightweight coverage with sun protection. No white cast. Enriched with zinc oxide and niacinamide for all skin tones.', description_ru: 'Лёгкое покрытие с солнцезащитой. Без белого следа. Обогащён оксидом цинка и ниацинамидом для всех тонов кожи.', price: 22.99, score: 68, rating: 4.5, src: 'amazon', img: 'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=800' },
    { title: 'Brow Lamination Kit DIY', description: 'Fluffy soap brows at home that last 6 weeks. Salon-grade formula. Includes everything needed. Step-by-step guide.', description_ru: 'Пушистые мыльные брови дома на 6 недель. Формула салонного уровня. Включает всё необходимое.', price: 19.99, score: 75, rating: 4.4, src: 'aliexpress', img: 'https://images.unsplash.com/photo-1512290923902-8a9f81dc236c?w=800' },
    { title: 'Snail Mucin Essence 96% 100ml', description: 'K-beauty cult ingredient for hydration and repair. 96% snail secretion filtrate plumps skin and fades scars overnight.', description_ru: 'Культовый ингредиент K-beauty для увлажнения и восстановления. 96% фильтрат секреции улитки разглаживает и осветляет шрамы.', price: 16.99, score: 70, rating: 4.7, src: 'amazon', img: 'https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?w=800' },
    { title: 'Pimple Patches Hydrocolloid 72-Pack', description: 'Flatten and heal pimples overnight. Absorbs pus and oil without popping. Invisible under makeup. Works in 6-8 hours.', description_ru: 'Выравнивают и заживляют прыщи за ночь. Поглощают содержимое без выдавливания. Невидимы под макияжем.', price: 9.99, score: 77, rating: 4.8, src: 'temu', img: 'https://images.unsplash.com/photo-1556228453-efd6c1ff04f6?w=800' },
    { title: 'Face Steamer Nano Ionic 30ml', description: 'Open pores and hydrate skin in 10 minutes. Nano-ionic steam penetrates 10x deeper than regular steam. USB portable.', description_ru: 'Откройте поры и увлажните кожу за 10 минут. Нано-ионный пар проникает в 10 раз глубже. USB портативный.', price: 26.99, score: 65, rating: 4.4, src: 'aliexpress', img: 'https://images.unsplash.com/photo-1608248597279-f99d160bfcbc?w=800' },
    { title: 'AHA BHA Exfoliating Toner 200ml', description: 'Chemical exfoliant that resurfaces and brightens skin. 7% AHA + 2% BHA clears pores and evens tone without irritation.', description_ru: 'Химический эксфолиант для обновления и осветления кожи. 7% AHA + 2% BHA очищает поры без раздражения.', price: 21.99, score: 69, rating: 4.6, src: 'amazon', img: 'https://images.unsplash.com/photo-1596755389378-c31d21fd1273?w=800' },
    { title: 'Vitamin C Brightening Serum 30ml', description: 'Fade dark spots and boost radiance with 20% vitamin C + ferulic acid. Antioxidant protection and collagen stimulation.', description_ru: 'Осветлите пятна и усильте сияние с 20% витамином C + феруловой кислотой. Антиоксидантная защита.', price: 19.99, score: 64, rating: 4.5, src: 'amazon', img: 'https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?w=800' },
    { title: 'Blackhead Vacuum Pore Cleanser', description: '5 suction levels to deep clean pores. LED display shows pore condition. 3 heads for different skin types. USB-C charged.', description_ru: '5 уровней всасывания для глубокой очистки пор. LED дисплей. 3 насадки для разных типов кожи. Зарядка USB-C.', price: 24.99, score: 63, rating: 4.3, src: 'temu', img: 'https://images.unsplash.com/photo-1556228453-efd6c1ff04f6?w=800' },
    { title: 'Eyebrow Trimmer Precision Women', description: 'Define and shape brows painlessly. Micro-precision blades. Dry/wet use. Includes 2 comb attachments. USB rechargeable.', description_ru: 'Очертите и придайте форму бровям безболезненно. Микро-точные лезвия. Сухое/влажное использование.', price: 16.99, score: 58, rating: 4.4, src: 'temu', img: 'https://images.unsplash.com/photo-1512290923902-8a9f81dc236c?w=800' },
    { title: 'Lash Lift & Tint Kit At-Home', description: 'Salon lashes at home that last 6-8 weeks. Lifts, curls, and tints lashes in under 45 minutes. Includes everything.', description_ru: 'Салонные ресницы дома на 6-8 недель. Поднимает, завивает и окрашивает за 45 минут. Включает всё.', price: 28.99, score: 72, rating: 4.4, src: 'aliexpress', img: 'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=800' },
    { title: 'Gua Sha Jade Stone Facial Tool', description: 'Sculpt and depuff your face in 10 minutes. Authentic jade reduces inflammation and improves lymphatic drainage naturally.', description_ru: 'Моделируйте и снимайте отёки лица за 10 минут. Натуральный нефрит снижает воспаление и улучшает лимфодренаж.', price: 13.99, score: 57, rating: 4.5, src: 'aliexpress', img: 'https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?w=800' },
    { title: 'Cleansing Balm Sherbet Texture', description: 'Melt away makeup and sunscreen without stripping skin. Transforms from balm to oil to milk. Leaves skin soft and hydrated.', description_ru: 'Растворяет макияж и санскрин не пересушивая кожу. Превращается из бальзама в масло и молочко.', price: 17.99, score: 68, rating: 4.6, src: 'amazon', img: 'https://images.unsplash.com/photo-1596755389378-c31d21fd1273?w=800' },

    // Home & Kitchen
    { title: 'Reusable Beeswax Food Wraps 6-Pack', description: 'Replace plastic wrap with sustainable beeswax wraps. Cover bowls, wrap cheese, sandwiches. Lasts 1 year. Compostable.', description_ru: 'Замените пластиковую пленку экологичными пчелиными обертками. Накрывайте миски, заворачивайте сыр. Служит год.', price: 19.99, score: 62, rating: 4.5, src: 'amazon', img: 'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=800' },
    { title: 'Countertop Compost Bin Stainless', description: 'Odor-free food waste collection. Charcoal filter eliminates smells. 1.3 gallon capacity. Easy-open lid. Rust-proof.', description_ru: 'Сбор пищевых отходов без запаха. Угольный фильтр устраняет запахи. 5 литров. Удобная крышка. Нержавеющий.', price: 34.99, score: 65, rating: 4.6, src: 'amazon', img: 'https://images.unsplash.com/photo-1507048331197-7d4ac70811cf?w=800' },
    { title: 'Breakfast Sandwich Maker Electric', description: 'Make a perfect egg sandwich in under 5 minutes. Cooks egg, meat, and bread simultaneously. Non-stick surfaces. Easy clean.', description_ru: 'Сделайте идеальный сэндвич с яйцом за 5 минут. Готовит яйцо, мясо и хлеб одновременно. Антипригарное покрытие.', price: 28.99, score: 70, rating: 4.4, src: 'amazon', img: 'https://images.unsplash.com/photo-1466637574441-749b8f19452f?w=800' },
    { title: 'Silicone Stretch Lids 9-Pack', description: 'Fit any bowl, can, or container. BPA-free food-grade silicone expands to create airtight seal. Dishwasher and microwave safe.', description_ru: 'Подходят для любой миски, банки или контейнера. Пищевой силикон создаёт герметичное уплотнение. Можно в посудомойку.', price: 14.99, score: 55, rating: 4.4, src: 'temu', img: 'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=800' },
    { title: 'Over-Sink Dish Drying Board', description: 'Maximize counter space with this expandable drying board. Rolls up for storage. Drainage channels dry dishes fast.', description_ru: 'Максимизируйте пространство столешницы. Расширяемая доска для сушки. Сворачивается для хранения. Быстрый дренаж.', price: 22.99, score: 67, rating: 4.5, src: 'amazon', img: 'https://images.unsplash.com/photo-1584568694244-14fbdf83bd30?w=800' },
    { title: 'Pour Over Coffee Dripper Glass', description: 'Craft barista-quality coffee at home. Borosilicate glass, heat-resistant to 400°F. Includes reusable stainless filter.', description_ru: 'Готовьте кофе как бариста дома. Боросиликатное стекло, жаростойкое до 200°C. Многоразовый фильтр из нержавейки.', price: 24.99, score: 68, rating: 4.6, src: 'amazon', img: 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=800' },
    { title: 'Bamboo Expandable Dish Rack', description: 'Natural bamboo rack expands from 16 to 22 inches. Air-dries dishes fast. Removable utensil holder and draining tray.', description_ru: 'Натуральная бамбуковая стойка раздвигается с 40 до 55 см. Быстро сушит посуду. Съёмный держатель приборов.', price: 32.99, score: 57, rating: 4.5, src: 'amazon', img: 'https://images.unsplash.com/photo-1584568694244-14fbdf83bd30?w=800' },
    { title: 'Magnetic Knife Strip Wood 16"', description: 'Keep knives sharp and accessible. Natural walnut wood with strong neodymium magnets. Holds 8+ knives securely.', description_ru: 'Держите ножи острыми и под рукой. Натуральный орех с мощными неодимовыми магнитами. Держит 8+ ножей.', price: 28.99, score: 63, rating: 4.6, src: 'amazon', img: 'https://images.unsplash.com/photo-1584568694244-14fbdf83bd30?w=800' },
    { title: 'Adjustable Measuring Cup Slide', description: 'One cup measures all amounts. Slide the plunger to set amount from 1 tbsp to 2 cups. Easy to read, easy to clean.', description_ru: 'Один стакан измеряет всё. Сдвиньте поршень на нужный объём от 1 ст. л. до 500 мл. Легко читать и мыть.', price: 11.99, score: 59, rating: 4.3, src: 'temu', img: 'https://images.unsplash.com/photo-1466637574441-749b8f19452f?w=800' },
    { title: 'Oil Dispenser Glass Pump 500ml', description: 'Control oil portions with a single pump. Borosilicate glass, drip-free spout. Measures 1 tsp per pump for healthy cooking.', description_ru: 'Контролируйте порции масла одним нажатием. Боросиликатное стекло без подтекания. 1 ч.л. на нажатие.', price: 18.99, score: 64, rating: 4.5, src: 'amazon', img: 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=800' },
    { title: 'Herb Stripper Multi-Hole Steel', description: 'Strip rosemary, thyme, and kale instantly. 8 hole sizes for any stem. Dishwasher safe stainless steel. Saves prep time.', description_ru: 'Мгновенно обрывайте розмарин, тимьян и листья. 8 размеров отверстий. Нержавеющая сталь, можно в посудомойку.', price: 9.99, score: 53, rating: 4.4, src: 'temu', img: 'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=800' },
    { title: 'Collapsible Silicone Colander', description: 'Save cabinet space with this foldable colander. Heat-resistant to 480°F. Perfect for pasta, vegetables, and berries.', description_ru: 'Экономьте место в шкафу со складным дуршлагом. Жаростойкий до 250°C. Идеален для пасты, овощей и ягод.', price: 14.99, score: 60, rating: 4.5, src: 'aliexpress', img: 'https://images.unsplash.com/photo-1466637574441-749b8f19452f?w=800' },
    { title: 'Bread Proofing Basket Set 2pc', description: 'Bake artisan sourdough at home. Natural rattan baskets create beautiful spiral pattern. Includes linen liner and scraper.', description_ru: 'Пеките ремесленную закваску дома. Натуральные ротанговые корзины создают красивый спиральный узор.', price: 26.99, score: 58, rating: 4.6, src: 'amazon', img: 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=800' },
    { title: 'Electric Spice Grinder Rechargeable', description: 'Fresh-ground spices in seconds. One-touch button, USB-C charging. Ceramic grinding bowl. No batteries needed.', description_ru: 'Свежемолотые специи за секунды. Кнопка одним касанием, зарядка USB-C. Керамическая чаша. Батарейки не нужны.', price: 22.99, score: 60, rating: 4.4, src: 'temu', img: 'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=800' },
    { title: 'Tortilla Warmer Insulated Cloth', description: 'Keep tortillas warm and soft for 1 hour. Insulated fabric works in microwave and oven. Holds 12 tortillas.', description_ru: 'Держите тортильи тёплыми и мягкими 1 час. Утеплённая ткань работает в микроволновке. Держит 12 тортилий.', price: 12.99, score: 52, rating: 4.3, src: 'amazon', img: 'https://images.unsplash.com/photo-1466637574441-749b8f19452f?w=800' },

    // Fitness & Sports
    { title: 'Jump Rope Weighted Adjustable', description: 'Burn 1000 calories per hour with this speed rope. Weighted handles for arm workout. Steel cable, 360° bearings.', description_ru: 'Сжигайте 1000 калорий в час со скакалкой. Утяжелённые ручки для тренировки рук. Стальной трос, подшипники 360°.', price: 19.99, score: 65, rating: 4.5, src: 'amazon', img: 'https://images.unsplash.com/photo-1598971861713-54ad16a7e72e?w=800' },
    { title: 'Pull Up Bar Doorframe No Screws', description: 'Install in seconds, no tools needed. Holds 300 lbs. Multi-grip positions for pull-ups, chin-ups, and rows.', description_ru: 'Установка за секунды, инструменты не нужны. Выдерживает 130 кг. Несколько позиций хвата для подтягиваний.', price: 34.99, score: 71, rating: 4.5, src: 'amazon', img: 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=800' },
    { title: 'Ab Wheel Roller + Knee Pad', description: 'Build core strength with one tool. Wide wheel for stability. Non-slip handles. Includes knee pad for comfort.', description_ru: 'Укрепите пресс одним инструментом. Широкое колесо для стабильности. Нескользящие ручки. Наколенник в комплекте.', price: 18.99, score: 68, rating: 4.4, src: 'temu', img: 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=800' },
    { title: 'Push Up Board 9-in-1 Color Coded', description: 'Target chest, back, shoulders, and triceps with 9 positions. Anti-slip base. Foldable for storage and travel.', description_ru: '9 позиций для груди, спины, плеч и трицепса. Нескользящее основание. Складывается для хранения.', price: 27.99, score: 72, rating: 4.5, src: 'amazon', img: 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=800' },
    { title: 'Resistance Loop Bands Mini 5-Pack', description: 'Activate glutes, hips, and legs effectively. Fabric bands with non-slip inner grip. 5 resistance levels from light to X-heavy.', description_ru: 'Эффективно активируйте ягодицы, бёдра и ноги. Тканевые ленты с нескользящим хватом. 5 уровней сопротивления.', price: 15.99, score: 66, rating: 4.5, src: 'temu', img: 'https://images.unsplash.com/photo-1598971861713-54ad16a7e72e?w=800' },
    { title: 'Foam Roller Massage Grid 13"', description: 'Release muscle tension and improve flexibility. High-density EVA foam. Grid pattern targets multiple tissue depths.', description_ru: 'Снимайте мышечное напряжение и улучшайте гибкость. Высокоплотная пена EVA. Рисетчатый узор воздействует на ткани.', price: 22.99, score: 55, rating: 4.5, src: 'amazon', img: 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?w=800' },
    { title: 'Grip Strengthener Adjustable 22-88lb', description: 'Build forearm and grip strength anywhere. Adjustable resistance. Counter tracks reps. Anti-slip ergonomic handle.', description_ru: 'Развивайте силу предплечий и хвата везде. Регулируемое сопротивление. Счётчик повторений. Антискользящая ручка.', price: 13.99, score: 57, rating: 4.4, src: 'temu', img: 'https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?w=800' },
    { title: 'Cooling Towel Instant Cool 3-Pack', description: 'Stay cool during workouts in any weather. Activates with water in 1 second. Stays cool for hours. Machine washable.', description_ru: 'Оставайтесь прохладными во время тренировок. Активируется водой за 1 секунду. Держит прохладу часами.', price: 16.99, score: 62, rating: 4.4, src: 'amazon', img: 'https://images.unsplash.com/photo-1598971861713-54ad16a7e72e?w=800' },
    { title: 'Running Vest Hydration Pack 2L', description: 'Run longer with 2L water capacity. Lightweight and bounce-free. Reflective strips. Fits chests 28"-46".', description_ru: 'Бегайте дольше с 2Л воды. Лёгкий и не прыгает. Светоотражающие полосы. Подходит для груди 70-115 см.', price: 38.99, score: 70, rating: 4.5, src: 'amazon', img: 'https://images.unsplash.com/photo-1541534741688-6078c6bfb5c5?w=800' },
    { title: 'Yoga Blocks 2-Pack EVA Foam', description: 'Improve alignment and deepen stretches. High-density EVA foam. Beveled edges for comfort. Non-slip surface.', description_ru: 'Улучшайте выравнивание и углубляйте растяжки. Высокоплотная пена EVA. Скошенные края. Нескользящая поверхность.', price: 17.99, score: 58, rating: 4.6, src: 'amazon', img: 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?w=800' },

    // Office & Productivity
    { title: 'Leather Desk Pad Large 31x15"', description: 'Protect your desk and elevate your workspace. Stitched edges, waterproof PU leather. Fits keyboard, mouse, and laptop.', description_ru: 'Защитите стол и улучшите рабочее место. Прошитые края, водонепроницаемая кожа PU. Подходит для клавиатуры и ноутбука.', price: 29.99, score: 67, rating: 4.7, src: 'amazon', img: 'https://images.unsplash.com/photo-1593642632559-0c6d3fc62b89?w=800' },
    { title: 'Monitor Riser Bamboo 2-Tier', description: 'Raise your monitor to eye level while using the shelf for storage. Natural bamboo. Holds up to 66 lbs.', description_ru: 'Поднимите монитор на уровень глаз используя полку для хранения. Натуральный бамбук. Выдерживает 30 кг.', price: 34.99, score: 63, rating: 4.6, src: 'amazon', img: 'https://images.unsplash.com/photo-1593642632559-0c6d3fc62b89?w=800' },
    { title: 'Ergonomic Wrist Rest Keyboard', description: 'Prevent carpal tunnel with memory foam support. Non-slip base. Anti-microbial cover. Fits full-size keyboards.', description_ru: 'Предотвратите туннельный синдром с поддержкой из памяти пены. Антискользящее основание. Противомикробный чехол.', price: 19.99, score: 66, rating: 4.5, src: 'amazon', img: 'https://images.unsplash.com/photo-1593642632559-0c6d3fc62b89?w=800' },
    { title: 'Document Scanner Wand Portable', description: 'Scan documents, receipts, and photos anywhere. Saves as PDF or JPEG. Connects via USB. 900 DPI resolution.', description_ru: 'Сканируйте документы, чеки и фото где угодно. Сохраняет в PDF или JPEG. Подключение через USB. 900 DPI.', price: 44.99, score: 74, rating: 4.3, src: 'amazon', img: 'https://images.unsplash.com/photo-1542744094-3a31f272c490?w=800' },
    { title: 'Label Maker Mini Handheld', description: 'Organize everything with printed labels. 180+ symbols. Prints in 6 font sizes. USB-C rechargeable. Bluetooth app control.', description_ru: 'Организуйте всё с печатными этикетками. 180+ символов. 6 размеров шрифта. Зарядка USB-C. Управление через Bluetooth.', price: 32.99, score: 62, rating: 4.4, src: 'amazon', img: 'https://images.unsplash.com/photo-1593642632559-0c6d3fc62b89?w=800' },
    { title: 'Whiteboard Wall Sticker Removable', description: 'Turn any wall into a whiteboard. No frame needed. Write, erase, repeat. Peel and stick installation. 48x36 inches.', description_ru: 'Превратите любую стену в маркерную доску. Без рамки. Пиши, стирай, повторяй. Наклеивается и снимается. 120x90 см.', price: 22.99, score: 65, rating: 4.4, src: 'aliexpress', img: 'https://images.unsplash.com/photo-1542744094-3a31f272c490?w=800' },
    { title: 'Noise Canceling Earplugs Reusable', description: 'Block up to 34dB of noise. Triple-flange design for secure fit. Washable silicone. Great for studying and sleeping.', description_ru: 'Блокируют до 34 дБ шума. Трёхгребенчатая конструкция. Моющийся силикон. Отлично для учёбы и сна.', price: 14.99, score: 70, rating: 4.5, src: 'amazon', img: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=800' },
    { title: 'Blue Light Reading Glasses +2.0', description: 'Reduce digital eye strain while reading. Blue light blocking lenses. Anti-glare coating. Lightweight spring hinges.', description_ru: 'Уменьшайте цифровую усталость глаз при чтении. Линзы, блокирующие синий свет. Антибликовое покрытие.', price: 18.99, score: 58, rating: 4.5, src: 'amazon', img: 'https://images.unsplash.com/photo-1574258495973-f010dfbb5371?w=800' },
    { title: 'Desktop Organizer Magnetic Pods', description: 'Modular magnetic desk organizer. Rearrange pods for pens, scissors, phones, and more. Weighted base stays put.', description_ru: 'Модульный магнитный органайзер для стола. Перемещайте секции для ручек, ножниц, телефона. Утяжелённое основание.', price: 26.99, score: 60, rating: 4.4, src: 'amazon', img: 'https://images.unsplash.com/photo-1593642632559-0c6d3fc62b89?w=800' },
    { title: 'Transparent Sticky Notes 4-Pack', description: 'See-through notes stick to any surface without blocking content underneath. Waterproof. Available in 4 colors.', description_ru: 'Прозрачные стикеры крепятся на любую поверхность не закрывая содержимое. Водонепроницаемые. 4 цвета.', price: 11.99, score: 54, rating: 4.3, src: 'temu', img: 'https://images.unsplash.com/photo-1542744094-3a31f272c490?w=800' },

    // Pet Products
    { title: 'Slow Feeder Bowl Anti-Bloat Dog', description: 'Slow down fast eaters and prevent bloat. Maze design reduces eating speed by 10x. BPA-free food-grade material.', description_ru: 'Замедлите быстрых едоков и предотвратите вздутие. Лабиринтный дизайн снижает скорость еды в 10 раз. Без BPA.', price: 16.99, score: 63, rating: 4.6, src: 'amazon', img: 'https://images.unsplash.com/photo-1587300003388-59208cc962cb?w=800' },
    { title: 'Cat Water Fountain 2.5L Silent', description: 'Encourage hydration with flowing water. Ultra-quiet pump under 35dB. Triple filtration. Stainless steel surface.', description_ru: 'Поощряйте гидратацию проточной водой. Ультратихий насос до 35 дБ. Тройная фильтрация. Нержавеющая поверхность.', price: 34.99, score: 71, rating: 4.6, src: 'amazon', img: 'https://images.unsplash.com/photo-1548199973-03cce0bbc87b?w=800' },
    { title: 'Pet Grooming Gloves Double-Sided', description: 'Remove loose fur while petting. Works on dogs, cats, and horses. Massage and groom simultaneously. Machine washable.', description_ru: 'Удаляйте линяющую шерсть во время поглаживания. Для собак, кошек и лошадей. Массаж и уход одновременно.', price: 14.99, score: 65, rating: 4.6, src: 'temu', img: 'https://images.unsplash.com/photo-1587300003388-59208cc962cb?w=800' },
    { title: 'Dog Paw Cleaner Portable Cup', description: 'Clean muddy paws in seconds. Silicone bristles remove dirt without scratching. Just dip, twist, and dry. Fits paws up to 2.5".', description_ru: 'Очищайте грязные лапы за секунды. Силиконовые щетинки удаляют грязь без царапин. Окунуть, повернуть, высушить.', price: 19.99, score: 72, rating: 4.5, src: 'amazon', img: 'https://images.unsplash.com/photo-1550159930-40066082a4fc?w=800' },
    { title: 'Retractable Dog Leash 16ft Tape', description: '16 ft of freedom with one-button lock. Reflective tape for night safety. Ergonomic anti-slip handle. For dogs up to 44 lbs.', description_ru: '5 метров свободы с блокировкой одной кнопкой. Светоотражающая лента для безопасности ночью. До 20 кг.', price: 22.99, score: 57, rating: 4.4, src: 'amazon', img: 'https://images.unsplash.com/photo-1587300003388-59208cc962cb?w=800' },

    // Travel Accessories
    { title: 'Compression Packing Cubes 6-Set', description: 'Pack twice as much with compression zippers. 6-piece set with different sizes for clothes, toiletries, and accessories.', description_ru: 'Упакуйте в два раза больше с компрессионными молниями. Набор из 6 предметов разных размеров.', price: 29.99, score: 68, rating: 4.6, src: 'amazon', img: 'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=800' },
    { title: 'Portable Door Lock Hotel Security', description: 'Add extra security to any hotel or Airbnb. Installs in seconds from inside. Withstands 600 lbs of force. TSA compliant.', description_ru: 'Дополнительная безопасность в любом отеле или Airbnb. Установка за секунды изнутри. Выдерживает 270 кг. Одобрен TSA.', price: 14.99, score: 73, rating: 4.5, src: 'amazon', img: 'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=800' },
    { title: 'Memory Foam Neck Pillow U-Shape', description: 'Sleep comfortably on any flight. Contours to your neck. Machine washable cover. Compresses to fist size for packing.', description_ru: 'Спите удобно в любом перелёте. Повторяет контур шеи. Съёмный чехол стирается в машине. Сжимается до размера кулака.', price: 24.99, score: 61, rating: 4.5, src: 'amazon', img: 'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=800' },
    { title: 'TSA Lock Combination 4-Pack', description: 'TSA-approved locks for luggage. 3-digit combination, no key needed. Zinc alloy construction. Available in 4 colors.', description_ru: 'Замки для багажа одобренные TSA. Комбинация из 3 цифр, ключ не нужен. Конструкция из цинкового сплава. 4 цвета.', price: 16.99, score: 58, rating: 4.4, src: 'temu', img: 'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=800' },
    { title: 'Travel Laundry Bag Mesh Waterproof', description: 'Keep dirty clothes separate from clean. Lightweight mesh allows air circulation. Drawstring closure. Doubles as wash bag.', description_ru: 'Держите грязную одежду отдельно от чистой. Лёгкая сетка обеспечивает вентиляцию. Завязки. Используется как мешок стирки.', price: 11.99, score: 54, rating: 4.4, src: 'temu', img: 'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=800' },

    // Kids & Toys
    { title: 'Kinetic Sand 2lbs Colored Set', description: 'Satisfying moldable sand that never dries out. Comes in 4 colors. Mess-free play — sticks to itself not hands. Ages 3+.', description_ru: 'Кинетический песок, который никогда не высыхает. 4 цвета. Не пачкается — прилипает к себе, не к рукам. От 3 лет.', price: 22.99, score: 67, rating: 4.5, src: 'amazon', img: 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800' },
    { title: 'Magnetic Drawing Board 16" Color', description: 'Endless drawing fun without paper waste. Color magnetic board. Erase with a slide. Includes 2 stamps and stylus.', description_ru: 'Бесконечное рисование без бумаги. Цветная магнитная доска. Стирание одним движением. 2 штампа и стилус в комплекте.', price: 18.99, score: 63, rating: 4.5, src: 'temu', img: 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800' },
    { title: 'Slime Kit 30 Colors Complete', description: 'All-in-one slime making kit. 30 colors of slime activator, glue, and accessories. Safe non-toxic ingredients. Ages 6+.', description_ru: 'Полный набор для изготовления слайма. 30 цветов активатора, клея и аксессуаров. Безопасные нетоксичные компоненты.', price: 24.99, score: 65, rating: 4.4, src: 'amazon', img: 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800' },
    { title: 'LED Light Up Sneakers Kids USB', description: 'Light up with every step in 7 colors. USB rechargeable, no batteries. Durable and waterproof. Sizes 1-6Y available.', description_ru: 'Светятся с каждым шагом в 7 цветах. Зарядка USB, без батареек. Прочные и водостойкие. Размеры 25-38.', price: 28.99, score: 70, rating: 4.4, src: 'aliexpress', img: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=800' },
    { title: 'Pop It Fidget Toy XXL Rainbow', description: 'Giant 12-inch rainbow pop it for satisfying sensory play. Push, pop, and repeat endlessly. Great for anxiety relief.', description_ru: 'Гигантский 30-сантиметровый поп-ит для сенсорной игры. Нажимай, лопай и повторяй. Отлично снимает тревогу.', price: 14.99, score: 55, rating: 4.3, src: 'temu', img: 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800' },
  ];

  return items.map((item, i) => ({
    title: item.title,
    description: item.description,
    description_ru: item.description_ru,
    price: item.price,
    source_url: `https://${item.src}.com/product/trend-${i + 1}`,
    source: item.src,
    images: [item.img, item.img],
    video_url: null,
    trend_score: item.score,
    rating: item.rating,
    scored_at: now,
    batch_date: today,
  }));
}

async function main() {
  console.log('🚀 Trends — Supabase Setup\n');

  // 1. Run schema DDL
  const schemaSQL = require('fs').readFileSync(
    path.resolve(__dirname, 'schema.sql'), 'utf8'
  );
  await runSQL(schemaSQL, 'schema.sql');

  const updateSQL = require('fs').readFileSync(
    path.resolve(__dirname, 'schema_update.sql'), 'utf8'
  );
  await runSQL(updateSQL, 'schema_update.sql');

  // 2. Seed products
  await seedProducts();

  // 3. Verify
  const { data, error } = await supabase.from('products').select('count');
  if (!error) {
    console.log(`\n📦 Products in DB: ${data?.[0]?.count ?? '?'}`);
  }

  console.log('\n🎉 Done! App is ready to use Supabase.');
}

main().catch(err => {
  console.error('Fatal:', err.message);
  process.exit(1);
});
