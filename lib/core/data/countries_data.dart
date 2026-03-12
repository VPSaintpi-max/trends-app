class CityData {
  final String nameRu;
  final String nameEn;
  final List<String> districtsRu;
  final List<String> districtsEn;

  const CityData({
    required this.nameRu,
    required this.nameEn,
    this.districtsRu = const [],
    this.districtsEn = const [],
  });
}

class CountryData {
  final String code;
  final String flag;
  final String nameRu;
  final String nameEn;
  final String group; // 'CIS' | 'Europe'
  final List<CityData> cities;

  const CountryData({
    required this.code,
    required this.flag,
    required this.nameRu,
    required this.nameEn,
    required this.group,
    required this.cities,
  });
}

// ─── All countries ──────────────────────────────────────────────────────────

const List<CountryData> kAllCountries = [...kCisCountries, ...kEuropeCountries];

// ─── CIS Countries ──────────────────────────────────────────────────────────

const List<CountryData> kCisCountries = [
  CountryData(
    code: 'RU', flag: '🇷🇺', nameRu: 'Россия', nameEn: 'Russia', group: 'CIS',
    cities: [
      CityData(
        nameRu: 'Москва', nameEn: 'Moscow',
        districtsRu: ['ЦАО', 'САО', 'СВАО', 'ВАО', 'ЮВАО', 'ЮАО', 'ЮЗАО', 'ЗАО', 'СЗАО', 'Зеленоград', 'Новомосковский', 'Троицкий'],
        districtsEn: ['CAD', 'NAD', 'NEAD', 'EAD', 'SEAD', 'SAD', 'SWAD', 'WAD', 'NWAD', 'Zelenograd', 'Novomoskovsky', 'Troitsky'],
      ),
      CityData(
        nameRu: 'Санкт-Петербург', nameEn: 'Saint Petersburg',
        districtsRu: ['Адмиралтейский', 'Василеостровский', 'Выборгский', 'Калининский', 'Кировский', 'Колпинский', 'Красногвардейский', 'Красносельский', 'Кронштадтский', 'Московский', 'Невский', 'Петроградский', 'Приморский', 'Фрунзенский', 'Центральный'],
        districtsEn: ['Admiralteysky', 'Vasileostrovsky', 'Vyborgsky', 'Kalininsky', 'Kirovsky', 'Kolpinsky', 'Krasnogvardeysky', 'Krasnoselsky', 'Kronshtadtsky', 'Moskovsky', 'Nevsky', 'Petrogradsky', 'Primorsky', 'Frunzensky', 'Tsentralny'],
      ),
      CityData(nameRu: 'Новосибирск', nameEn: 'Novosibirsk',
        districtsRu: ['Дзержинский', 'Железнодорожный', 'Заельцовский', 'Калининский', 'Кировский', 'Ленинский', 'Октябрьский', 'Первомайский', 'Советский', 'Центральный'],
        districtsEn: ['Dzerzhinsky', 'Zheleznodorozhny', 'Zaeltsovsky', 'Kalininsky', 'Kirovsky', 'Leninsky', 'Oktyabrsky', 'Pervomaysky', 'Sovetsky', 'Tsentralny'],
      ),
      CityData(nameRu: 'Екатеринбург', nameEn: 'Yekaterinburg',
        districtsRu: ['Верх-Исетский', 'Железнодорожный', 'Кировский', 'Ленинский', 'Октябрьский', 'Орджоникидзевский', 'Чкаловский'],
        districtsEn: ['Verkh-Isetsky', 'Zheleznodorozhny', 'Kirovsky', 'Leninsky', 'Oktyabrsky', 'Ordzhonikidzesky', 'Chkalovsky'],
      ),
      CityData(nameRu: 'Казань', nameEn: 'Kazan'),
      CityData(nameRu: 'Нижний Новгород', nameEn: 'Nizhny Novgorod'),
      CityData(nameRu: 'Красноярск', nameEn: 'Krasnoyarsk'),
      CityData(nameRu: 'Челябинск', nameEn: 'Chelyabinsk'),
      CityData(nameRu: 'Самара', nameEn: 'Samara'),
      CityData(nameRu: 'Уфа', nameEn: 'Ufa'),
      CityData(nameRu: 'Ростов-на-Дону', nameEn: 'Rostov-on-Don'),
      CityData(nameRu: 'Краснодар', nameEn: 'Krasnodar'),
      CityData(nameRu: 'Воронеж', nameEn: 'Voronezh'),
      CityData(nameRu: 'Пермь', nameEn: 'Perm'),
      CityData(nameRu: 'Волгоград', nameEn: 'Volgograd'),
      CityData(nameRu: 'Омск', nameEn: 'Omsk'),
      CityData(nameRu: 'Саратов', nameEn: 'Saratov'),
      CityData(nameRu: 'Тюмень', nameEn: 'Tyumen'),
      CityData(nameRu: 'Тольятти', nameEn: 'Tolyatti'),
      CityData(nameRu: 'Ижевск', nameEn: 'Izhevsk'),
      CityData(nameRu: 'Барнаул', nameEn: 'Barnaul'),
      CityData(nameRu: 'Ульяновск', nameEn: 'Ulyanovsk'),
      CityData(nameRu: 'Иркутск', nameEn: 'Irkutsk'),
      CityData(nameRu: 'Хабаровск', nameEn: 'Khabarovsk'),
      CityData(nameRu: 'Владивосток', nameEn: 'Vladivostok'),
      CityData(nameRu: 'Ярославль', nameEn: 'Yaroslavl'),
    ],
  ),

  CountryData(
    code: 'UA', flag: '🇺🇦', nameRu: 'Украина', nameEn: 'Ukraine', group: 'CIS',
    cities: [
      CityData(
        nameRu: 'Киев', nameEn: 'Kyiv',
        districtsRu: ['Голосеевский', 'Дарницкий', 'Деснянский', 'Днепровский', 'Оболонский', 'Печерский', 'Подольский', 'Святошинский', 'Соломенский', 'Шевченковский'],
        districtsEn: ['Holosiivskyi', 'Darnytskyi', 'Desnianskyi', 'Dniprovskyi', 'Obolonskyi', 'Pecherskyi', 'Podilskyi', 'Sviatoshynskyi', 'Solomianskyi', 'Shevchenkivskyi'],
      ),
      CityData(nameRu: 'Харьков', nameEn: 'Kharkiv'),
      CityData(nameRu: 'Одесса', nameEn: 'Odessa'),
      CityData(nameRu: 'Днепр', nameEn: 'Dnipro'),
      CityData(nameRu: 'Запорожье', nameEn: 'Zaporizhzhia'),
      CityData(nameRu: 'Львов', nameEn: 'Lviv'),
      CityData(nameRu: 'Николаев', nameEn: 'Mykolaiv'),
      CityData(nameRu: 'Винница', nameEn: 'Vinnytsia'),
      CityData(nameRu: 'Херсон', nameEn: 'Kherson'),
      CityData(nameRu: 'Кривой Рог', nameEn: 'Kryvyi Rih'),
    ],
  ),

  CountryData(
    code: 'BY', flag: '🇧🇾', nameRu: 'Беларусь', nameEn: 'Belarus', group: 'CIS',
    cities: [
      CityData(
        nameRu: 'Минск', nameEn: 'Minsk',
        districtsRu: ['Заводской', 'Ленинский', 'Московский', 'Октябрьский', 'Партизанский', 'Первомайский', 'Советский', 'Фрунзенский', 'Центральный'],
        districtsEn: ['Zavodskoy', 'Leninsky', 'Moskovsky', 'Oktyabrsky', 'Partizansky', 'Pervomaysky', 'Sovetsky', 'Frunzensky', 'Tsentralny'],
      ),
      CityData(nameRu: 'Гомель', nameEn: 'Gomel'),
      CityData(nameRu: 'Витебск', nameEn: 'Vitebsk'),
      CityData(nameRu: 'Могилёв', nameEn: 'Mogilev'),
      CityData(nameRu: 'Гродно', nameEn: 'Grodno'),
      CityData(nameRu: 'Брест', nameEn: 'Brest'),
    ],
  ),

  CountryData(
    code: 'KZ', flag: '🇰🇿', nameRu: 'Казахстан', nameEn: 'Kazakhstan', group: 'CIS',
    cities: [
      CityData(
        nameRu: 'Алматы', nameEn: 'Almaty',
        districtsRu: ['Алатауский', 'Алмалинский', 'Ауэзовский', 'Бостандыкский', 'Жетысуский', 'Медеуский', 'Наурызбайский', 'Турксибский'],
        districtsEn: ['Alatau', 'Almalы', 'Auezo', 'Bostandyk', 'Zhetыsu', 'Medeu', 'Naurыzbai', 'Turksib'],
      ),
      CityData(nameRu: 'Астана', nameEn: 'Astana',
        districtsRu: ['Алматинский', 'Байконур', 'Есиль', 'Нура', 'Сарыарка'],
        districtsEn: ['Almaty', 'Baikonur', 'Esil', 'Nura', 'Saryarka'],
      ),
      CityData(nameRu: 'Шымкент', nameEn: 'Shymkent'),
      CityData(nameRu: 'Актобе', nameEn: 'Aktobe'),
      CityData(nameRu: 'Тараз', nameEn: 'Taraz'),
      CityData(nameRu: 'Павлодар', nameEn: 'Pavlodar'),
      CityData(nameRu: 'Усть-Каменогорск', nameEn: 'Ust-Kamenogorsk'),
      CityData(nameRu: 'Семей', nameEn: 'Semey'),
      CityData(nameRu: 'Атырау', nameEn: 'Atyrau'),
      CityData(nameRu: 'Костанай', nameEn: 'Kostanay'),
    ],
  ),

  CountryData(
    code: 'UZ', flag: '🇺🇿', nameRu: 'Узбекистан', nameEn: 'Uzbekistan', group: 'CIS',
    cities: [
      CityData(
        nameRu: 'Ташкент', nameEn: 'Tashkent',
        districtsRu: ['Алмазарский', 'Бектемирский', 'Мирабадский', 'Мирзо-Улугбекский', 'Сергелийский', 'Учтепинский', 'Чиланзарский', 'Шайхантахурский', 'Яккасарайский', 'Янгихаётский', 'Юнусабадский'],
        districtsEn: ['Almazar', 'Bektemir', 'Mirabad', 'Mirzo Ulugbek', 'Sergeli', 'Uchtepa', 'Chilanzar', 'Shaykhantaur', 'Yakkasaray', 'Yangihayot', 'Yunusabad'],
      ),
      CityData(nameRu: 'Самарканд', nameEn: 'Samarkand'),
      CityData(nameRu: 'Наманган', nameEn: 'Namangan'),
      CityData(nameRu: 'Андижан', nameEn: 'Andijan'),
      CityData(nameRu: 'Фергана', nameEn: 'Fergana'),
      CityData(nameRu: 'Бухара', nameEn: 'Bukhara'),
    ],
  ),

  CountryData(
    code: 'AZ', flag: '🇦🇿', nameRu: 'Азербайджан', nameEn: 'Azerbaijan', group: 'CIS',
    cities: [
      CityData(nameRu: 'Баку', nameEn: 'Baku',
        districtsRu: ['Бинагадинский', 'Хазарский', 'Хатаинский', 'Низаминский', 'Наримановский', 'Сабаильский', 'Пираллахинский', 'Абшеронский', 'Гарадагский', 'Сабунчинский', 'Сураханский'],
        districtsEn: ['Binagadi', 'Khazar', 'Khatai', 'Nizami', 'Narimanov', 'Sabail', 'Pirallahi', 'Absheron', 'Garadagh', 'Sabunchu', 'Surakhani'],
      ),
      CityData(nameRu: 'Гянджа', nameEn: 'Ganja'),
      CityData(nameRu: 'Сумгаит', nameEn: 'Sumqayit'),
    ],
  ),

  CountryData(
    code: 'AM', flag: '🇦🇲', nameRu: 'Армения', nameEn: 'Armenia', group: 'CIS',
    cities: [
      CityData(nameRu: 'Ереван', nameEn: 'Yerevan',
        districtsRu: ['Аджапняк', 'Арабкир', 'Аван', 'Давиташен', 'Эребуни', 'Канакер-Зейтун', 'Малатия-Себастия', 'Нор Норк', 'Норк-Мараш', 'Нубарашен', 'Шенгавит', 'Центр'],
        districtsEn: ['Ajapnyak', 'Arabkir', 'Avan', 'Davtashen', 'Erebuni', 'Kanaker-Zeytun', 'Malatia-Sebastia', 'Nor Nork', 'Nork-Marash', 'Nubarashen', 'Shengavit', 'Center'],
      ),
      CityData(nameRu: 'Гюмри', nameEn: 'Gyumri'),
      CityData(nameRu: 'Ванадзор', nameEn: 'Vanadzor'),
    ],
  ),

  CountryData(
    code: 'GE', flag: '🇬🇪', nameRu: 'Грузия', nameEn: 'Georgia', group: 'CIS',
    cities: [
      CityData(nameRu: 'Тбилиси', nameEn: 'Tbilisi',
        districtsRu: ['Дидубе', 'Глдани', 'Исани', 'Крцаниси', 'Мтацминда', 'Надзаладеви', 'Самгори', 'Чугурети'],
        districtsEn: ['Didube', 'Gldani', 'Isani', 'Krtsanisi', 'Mtatsminda', 'Nadzaladevi', 'Samgori', 'Chugureti'],
      ),
      CityData(nameRu: 'Кутаиси', nameEn: 'Kutaisi'),
      CityData(nameRu: 'Батуми', nameEn: 'Batumi'),
    ],
  ),

  CountryData(
    code: 'MD', flag: '🇲🇩', nameRu: 'Молдова', nameEn: 'Moldova', group: 'CIS',
    cities: [
      CityData(nameRu: 'Кишинёв', nameEn: 'Chisinau'),
      CityData(nameRu: 'Бельцы', nameEn: 'Balti'),
      CityData(nameRu: 'Тирасполь', nameEn: 'Tiraspol'),
    ],
  ),

  CountryData(
    code: 'TJ', flag: '🇹🇯', nameRu: 'Таджикистан', nameEn: 'Tajikistan', group: 'CIS',
    cities: [
      CityData(nameRu: 'Душанбе', nameEn: 'Dushanbe'),
      CityData(nameRu: 'Худжанд', nameEn: 'Khujand'),
    ],
  ),

  CountryData(
    code: 'KG', flag: '🇰🇬', nameRu: 'Кыргызстан', nameEn: 'Kyrgyzstan', group: 'CIS',
    cities: [
      CityData(nameRu: 'Бишкек', nameEn: 'Bishkek'),
      CityData(nameRu: 'Ош', nameEn: 'Osh'),
    ],
  ),

  CountryData(
    code: 'TM', flag: '🇹🇲', nameRu: 'Туркменистан', nameEn: 'Turkmenistan', group: 'CIS',
    cities: [
      CityData(nameRu: 'Ашхабад', nameEn: 'Ashgabat'),
      CityData(nameRu: 'Туркменабат', nameEn: 'Turkmenabat'),
    ],
  ),
];

// ─── European Countries ──────────────────────────────────────────────────────

const List<CountryData> kEuropeCountries = [
  CountryData(
    code: 'DE', flag: '🇩🇪', nameRu: 'Германия', nameEn: 'Germany', group: 'Europe',
    cities: [
      CityData(nameRu: 'Берлин', nameEn: 'Berlin',
        districtsRu: ['Митте', 'Фридрихсхайн-Кройцберг', 'Панков', 'Шарлоттенбург-Вильмерсдорф', 'Шпандау', 'Штеглиц-Целендорф', 'Темпельхоф-Шёнеберг', 'Нойкёльн', 'Трептов-Кёпеник', 'Марцан-Хеллерсдорф', 'Лихтенберг', 'Райниккендорф'],
        districtsEn: ['Mitte', 'Friedrichshain-Kreuzberg', 'Pankow', 'Charlottenburg-Wilmersdorf', 'Spandau', 'Steglitz-Zehlendorf', 'Tempelhof-Schöneberg', 'Neukölln', 'Treptow-Köpenick', 'Marzahn-Hellersdorf', 'Lichtenberg', 'Reinickendorf'],
      ),
      CityData(nameRu: 'Гамбург', nameEn: 'Hamburg'),
      CityData(nameRu: 'Мюнхен', nameEn: 'Munich'),
      CityData(nameRu: 'Кёльн', nameEn: 'Cologne'),
      CityData(nameRu: 'Франкфурт', nameEn: 'Frankfurt'),
      CityData(nameRu: 'Штутгарт', nameEn: 'Stuttgart'),
      CityData(nameRu: 'Дюссельдорф', nameEn: 'Düsseldorf'),
      CityData(nameRu: 'Лейпциг', nameEn: 'Leipzig'),
      CityData(nameRu: 'Дортмунд', nameEn: 'Dortmund'),
      CityData(nameRu: 'Эссен', nameEn: 'Essen'),
    ],
  ),

  CountryData(
    code: 'FR', flag: '🇫🇷', nameRu: 'Франция', nameEn: 'France', group: 'Europe',
    cities: [
      CityData(nameRu: 'Париж', nameEn: 'Paris',
        districtsRu: ['1-й', '2-й', '3-й', '4-й', '5-й', '6-й', '7-й', '8-й', '9-й', '10-й', '11-й', '12-й', '13-й', '14-й', '15-й', '16-й', '17-й', '18-й', '19-й', '20-й'],
        districtsEn: ['1st', '2nd', '3rd', '4th', '5th', '6th', '7th', '8th', '9th', '10th', '11th', '12th', '13th', '14th', '15th', '16th', '17th', '18th', '19th', '20th'],
      ),
      CityData(nameRu: 'Марсель', nameEn: 'Marseille'),
      CityData(nameRu: 'Лион', nameEn: 'Lyon'),
      CityData(nameRu: 'Тулуза', nameEn: 'Toulouse'),
      CityData(nameRu: 'Ницца', nameEn: 'Nice'),
      CityData(nameRu: 'Нант', nameEn: 'Nantes'),
      CityData(nameRu: 'Страсбург', nameEn: 'Strasbourg'),
      CityData(nameRu: 'Бордо', nameEn: 'Bordeaux'),
    ],
  ),

  CountryData(
    code: 'GB', flag: '🇬🇧', nameRu: 'Великобритания', nameEn: 'United Kingdom', group: 'Europe',
    cities: [
      CityData(nameRu: 'Лондон', nameEn: 'London',
        districtsRu: ['Сити', 'Вестминстер', 'Кенсингтон', 'Камден', 'Хакни', 'Тауэр Хамлетс', 'Гринвич', 'Ламбет', 'Саутварк', 'Льюишем', 'Ислингтон', 'Хаммерсмит'],
        districtsEn: ['City', 'Westminster', 'Kensington', 'Camden', 'Hackney', 'Tower Hamlets', 'Greenwich', 'Lambeth', 'Southwark', 'Lewisham', 'Islington', 'Hammersmith'],
      ),
      CityData(nameRu: 'Манчестер', nameEn: 'Manchester'),
      CityData(nameRu: 'Бирмингем', nameEn: 'Birmingham'),
      CityData(nameRu: 'Лидс', nameEn: 'Leeds'),
      CityData(nameRu: 'Глазго', nameEn: 'Glasgow'),
      CityData(nameRu: 'Эдинбург', nameEn: 'Edinburgh'),
      CityData(nameRu: 'Бристоль', nameEn: 'Bristol'),
      CityData(nameRu: 'Ливерпуль', nameEn: 'Liverpool'),
    ],
  ),

  CountryData(
    code: 'IT', flag: '🇮🇹', nameRu: 'Италия', nameEn: 'Italy', group: 'Europe',
    cities: [
      CityData(nameRu: 'Рим', nameEn: 'Rome'),
      CityData(nameRu: 'Милан', nameEn: 'Milan'),
      CityData(nameRu: 'Неаполь', nameEn: 'Naples'),
      CityData(nameRu: 'Турин', nameEn: 'Turin'),
      CityData(nameRu: 'Флоренция', nameEn: 'Florence'),
      CityData(nameRu: 'Болонья', nameEn: 'Bologna'),
      CityData(nameRu: 'Венеция', nameEn: 'Venice'),
      CityData(nameRu: 'Генуя', nameEn: 'Genoa'),
    ],
  ),

  CountryData(
    code: 'ES', flag: '🇪🇸', nameRu: 'Испания', nameEn: 'Spain', group: 'Europe',
    cities: [
      CityData(nameRu: 'Мадрид', nameEn: 'Madrid'),
      CityData(nameRu: 'Барселона', nameEn: 'Barcelona'),
      CityData(nameRu: 'Валенсия', nameEn: 'Valencia'),
      CityData(nameRu: 'Севилья', nameEn: 'Seville'),
      CityData(nameRu: 'Бильбао', nameEn: 'Bilbao'),
      CityData(nameRu: 'Малага', nameEn: 'Malaga'),
    ],
  ),

  CountryData(
    code: 'PL', flag: '🇵🇱', nameRu: 'Польша', nameEn: 'Poland', group: 'Europe',
    cities: [
      CityData(nameRu: 'Варшава', nameEn: 'Warsaw'),
      CityData(nameRu: 'Краков', nameEn: 'Krakow'),
      CityData(nameRu: 'Лодзь', nameEn: 'Łódź'),
      CityData(nameRu: 'Вроцлав', nameEn: 'Wrocław'),
      CityData(nameRu: 'Познань', nameEn: 'Poznań'),
      CityData(nameRu: 'Гданьск', nameEn: 'Gdańsk'),
    ],
  ),

  CountryData(
    code: 'NL', flag: '🇳🇱', nameRu: 'Нидерланды', nameEn: 'Netherlands', group: 'Europe',
    cities: [
      CityData(nameRu: 'Амстердам', nameEn: 'Amsterdam'),
      CityData(nameRu: 'Роттердам', nameEn: 'Rotterdam'),
      CityData(nameRu: 'Гаага', nameEn: 'The Hague'),
      CityData(nameRu: 'Утрехт', nameEn: 'Utrecht'),
      CityData(nameRu: 'Эйндховен', nameEn: 'Eindhoven'),
    ],
  ),

  CountryData(
    code: 'BE', flag: '🇧🇪', nameRu: 'Бельгия', nameEn: 'Belgium', group: 'Europe',
    cities: [
      CityData(nameRu: 'Брюссель', nameEn: 'Brussels'),
      CityData(nameRu: 'Антверпен', nameEn: 'Antwerp'),
      CityData(nameRu: 'Гент', nameEn: 'Ghent'),
      CityData(nameRu: 'Брюгге', nameEn: 'Bruges'),
    ],
  ),

  CountryData(
    code: 'SE', flag: '🇸🇪', nameRu: 'Швеция', nameEn: 'Sweden', group: 'Europe',
    cities: [
      CityData(nameRu: 'Стокгольм', nameEn: 'Stockholm'),
      CityData(nameRu: 'Гётеборг', nameEn: 'Gothenburg'),
      CityData(nameRu: 'Мальмё', nameEn: 'Malmö'),
      CityData(nameRu: 'Уппсала', nameEn: 'Uppsala'),
    ],
  ),

  CountryData(
    code: 'NO', flag: '🇳🇴', nameRu: 'Норвегия', nameEn: 'Norway', group: 'Europe',
    cities: [
      CityData(nameRu: 'Осло', nameEn: 'Oslo'),
      CityData(nameRu: 'Берген', nameEn: 'Bergen'),
      CityData(nameRu: 'Тронхейм', nameEn: 'Trondheim'),
    ],
  ),

  CountryData(
    code: 'DK', flag: '🇩🇰', nameRu: 'Дания', nameEn: 'Denmark', group: 'Europe',
    cities: [
      CityData(nameRu: 'Копенгаген', nameEn: 'Copenhagen'),
      CityData(nameRu: 'Орхус', nameEn: 'Aarhus'),
      CityData(nameRu: 'Оденсе', nameEn: 'Odense'),
    ],
  ),

  CountryData(
    code: 'FI', flag: '🇫🇮', nameRu: 'Финляндия', nameEn: 'Finland', group: 'Europe',
    cities: [
      CityData(nameRu: 'Хельсинки', nameEn: 'Helsinki'),
      CityData(nameRu: 'Эспоо', nameEn: 'Espoo'),
      CityData(nameRu: 'Тампере', nameEn: 'Tampere'),
    ],
  ),

  CountryData(
    code: 'CH', flag: '🇨🇭', nameRu: 'Швейцария', nameEn: 'Switzerland', group: 'Europe',
    cities: [
      CityData(nameRu: 'Цюрих', nameEn: 'Zurich'),
      CityData(nameRu: 'Женева', nameEn: 'Geneva'),
      CityData(nameRu: 'Базель', nameEn: 'Basel'),
      CityData(nameRu: 'Берн', nameEn: 'Bern'),
      CityData(nameRu: 'Лозанна', nameEn: 'Lausanne'),
    ],
  ),

  CountryData(
    code: 'AT', flag: '🇦🇹', nameRu: 'Австрия', nameEn: 'Austria', group: 'Europe',
    cities: [
      CityData(nameRu: 'Вена', nameEn: 'Vienna'),
      CityData(nameRu: 'Грац', nameEn: 'Graz'),
      CityData(nameRu: 'Линц', nameEn: 'Linz'),
      CityData(nameRu: 'Зальцбург', nameEn: 'Salzburg'),
    ],
  ),

  CountryData(
    code: 'CZ', flag: '🇨🇿', nameRu: 'Чехия', nameEn: 'Czech Republic', group: 'Europe',
    cities: [
      CityData(nameRu: 'Прага', nameEn: 'Prague'),
      CityData(nameRu: 'Брно', nameEn: 'Brno'),
      CityData(nameRu: 'Острава', nameEn: 'Ostrava'),
    ],
  ),

  CountryData(
    code: 'PT', flag: '🇵🇹', nameRu: 'Португалия', nameEn: 'Portugal', group: 'Europe',
    cities: [
      CityData(nameRu: 'Лиссабон', nameEn: 'Lisbon'),
      CityData(nameRu: 'Порто', nameEn: 'Porto'),
      CityData(nameRu: 'Брага', nameEn: 'Braga'),
    ],
  ),

  CountryData(
    code: 'RO', flag: '🇷🇴', nameRu: 'Румыния', nameEn: 'Romania', group: 'Europe',
    cities: [
      CityData(nameRu: 'Бухарест', nameEn: 'Bucharest'),
      CityData(nameRu: 'Клуж-Напока', nameEn: 'Cluj-Napoca'),
      CityData(nameRu: 'Тимишоара', nameEn: 'Timișoara'),
    ],
  ),

  CountryData(
    code: 'HU', flag: '🇭🇺', nameRu: 'Венгрия', nameEn: 'Hungary', group: 'Europe',
    cities: [
      CityData(nameRu: 'Будапешт', nameEn: 'Budapest'),
      CityData(nameRu: 'Дебрецен', nameEn: 'Debrecen'),
      CityData(nameRu: 'Мишкольц', nameEn: 'Miskolc'),
    ],
  ),

  CountryData(
    code: 'GR', flag: '🇬🇷', nameRu: 'Греция', nameEn: 'Greece', group: 'Europe',
    cities: [
      CityData(nameRu: 'Афины', nameEn: 'Athens'),
      CityData(nameRu: 'Салоники', nameEn: 'Thessaloniki'),
      CityData(nameRu: 'Пирей', nameEn: 'Piraeus'),
    ],
  ),

  CountryData(
    code: 'BG', flag: '🇧🇬', nameRu: 'Болгария', nameEn: 'Bulgaria', group: 'Europe',
    cities: [
      CityData(nameRu: 'София', nameEn: 'Sofia'),
      CityData(nameRu: 'Пловдив', nameEn: 'Plovdiv'),
      CityData(nameRu: 'Варна', nameEn: 'Varna'),
    ],
  ),

  CountryData(
    code: 'HR', flag: '🇭🇷', nameRu: 'Хорватия', nameEn: 'Croatia', group: 'Europe',
    cities: [
      CityData(nameRu: 'Загреб', nameEn: 'Zagreb'),
      CityData(nameRu: 'Сплит', nameEn: 'Split'),
      CityData(nameRu: 'Риека', nameEn: 'Rijeka'),
    ],
  ),

  CountryData(
    code: 'SK', flag: '🇸🇰', nameRu: 'Словакия', nameEn: 'Slovakia', group: 'Europe',
    cities: [
      CityData(nameRu: 'Братислава', nameEn: 'Bratislava'),
      CityData(nameRu: 'Кошице', nameEn: 'Košice'),
    ],
  ),

  CountryData(
    code: 'SI', flag: '🇸🇮', nameRu: 'Словения', nameEn: 'Slovenia', group: 'Europe',
    cities: [
      CityData(nameRu: 'Любляна', nameEn: 'Ljubljana'),
      CityData(nameRu: 'Марибор', nameEn: 'Maribor'),
    ],
  ),

  CountryData(
    code: 'EE', flag: '🇪🇪', nameRu: 'Эстония', nameEn: 'Estonia', group: 'Europe',
    cities: [
      CityData(nameRu: 'Таллин', nameEn: 'Tallinn'),
      CityData(nameRu: 'Тарту', nameEn: 'Tartu'),
    ],
  ),

  CountryData(
    code: 'LV', flag: '🇱🇻', nameRu: 'Латвия', nameEn: 'Latvia', group: 'Europe',
    cities: [
      CityData(nameRu: 'Рига', nameEn: 'Riga'),
      CityData(nameRu: 'Даугавпилс', nameEn: 'Daugavpils'),
    ],
  ),

  CountryData(
    code: 'LT', flag: '🇱🇹', nameRu: 'Литва', nameEn: 'Lithuania', group: 'Europe',
    cities: [
      CityData(nameRu: 'Вильнюс', nameEn: 'Vilnius'),
      CityData(nameRu: 'Каунас', nameEn: 'Kaunas'),
      CityData(nameRu: 'Клайпеда', nameEn: 'Klaipėda'),
    ],
  ),

  CountryData(
    code: 'RS', flag: '🇷🇸', nameRu: 'Сербия', nameEn: 'Serbia', group: 'Europe',
    cities: [
      CityData(nameRu: 'Белград', nameEn: 'Belgrade'),
      CityData(nameRu: 'Нови-Сад', nameEn: 'Novi Sad'),
      CityData(nameRu: 'Ниш', nameEn: 'Niš'),
    ],
  ),

  CountryData(
    code: 'IE', flag: '🇮🇪', nameRu: 'Ирландия', nameEn: 'Ireland', group: 'Europe',
    cities: [
      CityData(nameRu: 'Дублин', nameEn: 'Dublin'),
      CityData(nameRu: 'Корк', nameEn: 'Cork'),
    ],
  ),

  CountryData(
    code: 'LU', flag: '🇱🇺', nameRu: 'Люксембург', nameEn: 'Luxembourg', group: 'Europe',
    cities: [
      CityData(nameRu: 'Люксембург', nameEn: 'Luxembourg City'),
    ],
  ),

  CountryData(
    code: 'MT', flag: '🇲🇹', nameRu: 'Мальта', nameEn: 'Malta', group: 'Europe',
    cities: [
      CityData(nameRu: 'Валлетта', nameEn: 'Valletta'),
      CityData(nameRu: 'Слима', nameEn: 'Sliema'),
    ],
  ),

  CountryData(
    code: 'CY', flag: '🇨🇾', nameRu: 'Кипр', nameEn: 'Cyprus', group: 'Europe',
    cities: [
      CityData(nameRu: 'Никосия', nameEn: 'Nicosia'),
      CityData(nameRu: 'Лимасол', nameEn: 'Limassol'),
    ],
  ),

  CountryData(
    code: 'IS', flag: '🇮🇸', nameRu: 'Исландия', nameEn: 'Iceland', group: 'Europe',
    cities: [
      CityData(nameRu: 'Рейкьявик', nameEn: 'Reykjavik'),
    ],
  ),
];

// ─── Helpers ────────────────────────────────────────────────────────────────

CountryData? findCountryByCode(String isoCode) {
  try {
    return kAllCountries.firstWhere(
      (c) => c.code.toLowerCase() == isoCode.toLowerCase(),
    );
  } catch (_) {
    return null;
  }
}

CityData? findCityInCountry(CountryData country, String cityName) {
  final name = cityName.toLowerCase();
  try {
    return country.cities.firstWhere(
      (c) =>
          c.nameEn.toLowerCase().contains(name) ||
          c.nameRu.toLowerCase().contains(name),
    );
  } catch (_) {
    return null;
  }
}
