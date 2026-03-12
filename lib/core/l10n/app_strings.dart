import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/locale_provider.dart';

class S {
  final bool _ru;
  const S._(this._ru);

  // ─── General ───────────────────────────────────────────────────
  String get appName      => 'TRENDS';
  String get loading      => _ru ? 'Загрузка...'         : 'Loading...';
  String get retry        => _ru ? 'Повторить'           : 'Retry';
  String get cancel       => _ru ? 'Отмена'              : 'Cancel';
  String get save         => _ru ? 'Сохранить'           : 'Save';
  String get error        => _ru ? 'Ошибка'              : 'Error';

  // ─── Splash ────────────────────────────────────────────────────
  String get splashTagline   => _ru ? 'Покупай то, что в тренде' : 'Shop what\'s hot right now';
  String get splashScanning  => _ru ? 'Сканируем источники...'   : 'Scanning sources...';
  String get splashFound     => _ru ? 'Тренды найдены! ✨'        : 'Trends found! ✨';

  // ─── Home ──────────────────────────────────────────────────────
  String get addToCart    => _ru ? 'В корзину'           : 'Add to Cart';
  String get viewInCart   => _ru ? 'Смотреть в корзине →': 'View in Cart →';
  String get noTrends     => _ru ? 'Не удалось загрузить тренды' : 'Could not load trends';

  // ─── Product ───────────────────────────────────────────────────
  String get trendScore   => _ru ? 'Тренд'               : 'Trend';
  String get aboutItem    => _ru ? 'О товаре'            : 'About this item';
  String get delivery     => _ru ? 'Доставка'            : 'Delivery options';
  String get freeShipping => _ru ? '✓ Бесплатная доставка от \$50' : '✓ Free shipping on orders over \$50';
  String get buyNow       => _ru ? 'Купить сейчас'       : 'Buy Now';
  String get photos       => _ru ? 'Фото'                : 'Photos';
  String get video        => _ru ? 'Видео'               : 'Video';
  String get addedToCart  => _ru ? 'Добавлено в корзину!' : 'Added to cart!';

  // ─── Delivery options ──────────────────────────────────────────
  String get stdDelivery  => _ru ? 'Стандартная доставка'  : 'Standard Delivery';
  String get stdDays      => _ru ? '7–14 дней'             : '7–14 days';
  String get expDelivery  => _ru ? 'Экспресс доставка'     : 'Express Delivery';
  String get expDays      => _ru ? '3–5 дней'              : '3–5 days';
  String get freeDelivery => _ru ? 'Бесплатная доставка'   : 'Free Delivery';
  String get freeDays     => _ru ? '14–21 день · от \$50'  : '14–21 days · Orders over \$50';

  // ─── Cart ──────────────────────────────────────────────────────
  String get cart         => _ru ? 'Корзина'             : 'Cart';
  String get emptyCart    => _ru ? 'Корзина пуста'       : 'Your cart is empty';
  String get emptyCartSub => _ru ? 'Добавьте товары из ленты трендов' : 'Add trending products to get started';
  String get browseTrends => _ru ? 'Смотреть тренды'     : 'Browse Trends';
  String get clearCart    => _ru ? 'Очистить корзину?'   : 'Clear cart?';
  String get clearCartMsg => _ru ? 'Все товары будут удалены.' : 'All items will be removed.';
  String get clear        => _ru ? 'Очистить'            : 'Clear';
  String get free         => _ru ? 'БЕСПЛАТНО'           : 'FREE';
  String get total        => _ru ? 'Итого'               : 'Total';
  String get subtotal     => _ru ? 'Подытог'             : 'Subtotal';
  String get checkout     => _ru ? 'Оформить заказ'      : 'Checkout';

  // ─── Checkout ──────────────────────────────────────────────────
  String get checkoutTitle   => _ru ? 'Оформление'       : 'Checkout';
  String get address         => _ru ? 'Адрес доставки'   : 'Delivery Address';
  String get pay             => _ru ? 'Оплата'           : 'Pay';
  String get continueTxt     => _ru ? 'Продолжить'       : 'Continue';
  String get payNow          => _ru ? 'Оплатить'         : 'Pay';
  String get deliverTo       => _ru ? 'Доставить по адресу' : 'Deliver to';
  String get deliveryMethod  => _ru ? 'Способ доставки'  : 'Delivery method';
  String get securePayment   => _ru ? 'Безопасная оплата через Stripe' : 'Secure payment via Stripe';
  String get orderPlaced     => _ru ? 'Заказ оформлен!'  : 'Order Placed!';
  String get orderConfirmed  => _ru ? 'Ваш заказ подтверждён.\nМы уведомим вас об отправке.' : 'Your order has been confirmed.\nWe\'ll notify you when it ships.';
  String get viewOrders      => _ru ? 'Мои заказы'       : 'View Orders';
  String get continueShopping=> _ru ? 'Продолжить покупки': 'Continue Shopping';

  // ─── Form fields ───────────────────────────────────────────────
  String get fullName     => _ru ? 'Имя и фамилия'       : 'Full Name';
  String get phone        => _ru ? 'Телефон'             : 'Phone Number';
  String get country      => _ru ? 'Страна'              : 'Country';
  String get region       => _ru ? 'Регион / Область'    : 'Region / State';
  String get city         => _ru ? 'Город'               : 'City';
  String get district     => _ru ? 'Район'               : 'District';
  String get zip          => _ru ? 'Почтовый индекс'     : 'ZIP / Postal Code';
  String get street       => _ru ? 'Улица, дом'          : 'Street Address';
  String get apartment    => _ru ? 'Квартира / офис'     : 'Apartment / Suite';
  String get required     => _ru ? 'Обязательное поле'   : 'Required';
  String get addressSection => _ru ? 'Адрес'             : 'Address';

  // ─── Orders ────────────────────────────────────────────────────
  String get myOrders     => _ru ? 'Мои заказы'          : 'My Orders';
  String get noOrders     => _ru ? 'Заказов пока нет'    : 'No orders yet';
  String get order        => _ru ? 'Заказ'               : 'Order';

  // ─── Profile ───────────────────────────────────────────────────
  String get profile      => _ru ? 'Профиль'             : 'Profile';
  String get orders       => _ru ? 'Заказы'              : 'Orders';
  String get trackDelivery=> _ru ? 'Отследить доставку'  : 'Track Delivery';
  String get account      => _ru ? 'Аккаунт'             : 'Account';
  String get personalInfo => _ru ? 'Личные данные'       : 'Personal Info';
  String get savedAddress => _ru ? 'Адреса доставки'     : 'Saved Addresses';
  String get paymentMethods=>_ru ? 'Способы оплаты'      : 'Payment Methods';
  String get settings     => _ru ? 'Настройки'           : 'Settings';
  String get notifications=> _ru ? 'Уведомления'         : 'Notifications';
  String get language     => _ru ? 'Язык'                : 'Language';
  String get darkMode     => _ru ? 'Тёмная тема'         : 'Dark Mode';
  String get support      => _ru ? 'Поддержка'           : 'Support';
  String get helpCenter   => _ru ? 'Центр помощи'        : 'Help Center';
  String get about        => _ru ? 'О приложении Trends' : 'About Trends';
  String get saved        => _ru ? 'Сэкономлено'         : 'Saved';
  String get signOut      => _ru ? 'Выйти'               : 'Sign Out';
  String get signOutQ     => _ru ? 'Выйти из аккаунта?'  : 'Sign Out?';
  String get signOutMsg   => _ru ? 'Вы будете выключены из своего аккаунта.' : 'You will be signed out of your account.';
  String get currentLang  => _ru ? 'Русский'             : 'English';

  // ─── Personal info sheet ───────────────────────────────────────
  String get editPersonalInfo => _ru ? 'Личные данные'   : 'Personal Info';
  String get dateOfBirth  => _ru ? 'Дата рождения'       : 'Date of Birth';
  String get gender       => _ru ? 'Пол'                 : 'Gender';
  String get genderMale   => _ru ? 'Мужской'             : 'Male';
  String get genderFemale => _ru ? 'Женский'             : 'Female';
  String get genderOther  => _ru ? 'Другой'              : 'Other';
  String get emailLabel   => _ru ? 'Email'               : 'Email';
  String get emailReadOnly=> _ru ? 'Нельзя изменить'     : 'Cannot be changed';
  String get changesSaved => _ru ? 'Данные сохранены'    : 'Changes saved';

  // ─── Payment methods sheet ─────────────────────────────────────
  String get addCard        => _ru ? 'Добавить карту'     : 'Add Card';
  String get cardNumber     => _ru ? 'Номер карты'        : 'Card Number';
  String get cardHolder     => _ru ? 'Имя держателя'      : 'Cardholder Name';
  String get expiryDate     => _ru ? 'Срок действия'      : 'Expiry Date';
  String get cvv            => _ru ? 'CVV'                : 'CVV';
  String get googlePay      => _ru ? 'Google Pay'         : 'Google Pay';
  String get googlePaySub   => _ru ? 'Быстрая оплата через Google Pay' : 'Fast checkout with Google Pay';
  String get noCards        => _ru ? 'Нет сохранённых карт' : 'No saved cards';
  String get cardAdded      => _ru ? 'Карта добавлена'    : 'Card added';
  String get cardRemoved    => _ru ? 'Карта удалена'      : 'Card removed';
  String get defaultCard    => _ru ? 'Основная'           : 'Default';
  String get setDefault     => _ru ? 'Сделать основной'   : 'Set as Default';
  String get removeCard     => _ru ? 'Удалить'            : 'Remove';

  // ─── Saved address sheet ───────────────────────────────────────
  String get editAddress    => _ru ? 'Адрес доставки'     : 'Delivery Address';
  String get noSavedAddress => _ru ? 'Адрес не указан'    : 'No saved address';
  String get addressSaved   => _ru ? '✓ Адрес сохранён'   : '✓ Address saved';
  String get deleteAddress  => _ru ? 'Удалить адрес'      : 'Delete Address';
  String get useForCheckout => _ru ? 'Используется при оформлении заказа' : 'Used when placing orders';
}

/// Access strings from a widget via `ref.s` or `context.s` (with provider).
final stringsProvider = Provider<S>((ref) {
  final locale = ref.watch(localeProvider);
  return S._(locale.languageCode == 'ru');
});

/// Convenience extension so any ConsumerWidget can call `ref.s.cart` etc.
extension StringsRef on WidgetRef {
  S get s => watch(stringsProvider);
}
