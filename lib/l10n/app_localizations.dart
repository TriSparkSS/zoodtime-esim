import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// App languages — default English.
enum AppLanguage {
  en('en', 'English'),
  ru('ru', 'Русский'),
  tj('tj', 'Тоҷикӣ'),
  es('es', 'Español'),
  de('de', 'Deutsch'),
  fr('fr', 'Français'),
  ar('ar', 'العربية');

  const AppLanguage(this.code, this.label);
  final String code;
  final String label;

  Locale get locale => Locale(code);

  static AppLanguage fromCode(String code) {
    return AppLanguage.values.firstWhere(
      (l) => l.code == code,
      orElse: () => AppLanguage.en,
    );
  }
}

/// Reads `order.locale` (or any locale tag) and returns a supported
/// language. Missing or unsupported values fall back to English.
AppLanguage resolveOrderLanguage(String? locale) {
  final code = (locale ?? '').trim().toLowerCase().split(RegExp(r'[_-]')).first;
  for (final lang in AppLanguage.values) {
    if (lang.code == code) return lang;
  }
  return AppLanguage.en;
}

final localeProvider = StateProvider<AppLanguage>((ref) => AppLanguage.en);

class AppLocalizations {
  AppLocalizations(this.appLanguage);

  final AppLanguage appLanguage;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(AppLanguage.en);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const supportedLocales = [
    Locale('en'),
    Locale('ru'),
    Locale('tj'),
    Locale('es'),
    Locale('de'),
    Locale('fr'),
    Locale('ar'),
  ];

  String get _l => appLanguage.code;

  String _t(Map<String, String> m) => m[_l] ?? m['en'] ?? m.values.first;

  String get appName => _t(const {
    'ru': 'eSIMo',
    'tj': 'eSIMo',
    'en': 'eSIMo',
    'es': 'eSIMo',
    'de': 'eSIMo',
    'fr': 'eSIMo',
    'ar': 'eSIMo',
  });

  String get home => _t(const {
    'ru': 'Главная',
    'tj': 'Асосӣ',
    'en': 'Home',
    'es': 'Inicio',
    'de': 'Start',
    'fr': 'Accueil',
    'ar': 'الرئيسية',
  });

  String get myEsims => _t(const {
    'ru': 'Мои eSIM',
    'tj': 'eSIM-ҳои ман',
    'en': 'My eSIMs',
    'es': 'Mis eSIM',
    'de': 'Meine eSIMs',
    'fr': 'Mes eSIM',
    'ar': 'شرائح eSIM',
  });

  String get esimor => _t(const {'en': 'eSIMore', 'ru': 'eSIMore'});

  String get shareAndEarn =>
      _t(const {'en': 'Share and Earn', 'ru': 'Поделиться и заработать'});

  String get popularEsim =>
      _t(const {'en': 'Popular eSIM', 'ru': 'Популярные eSIM'});

  String get allEsimDestinations =>
      _t(const {'en': 'All eSIM destinations', 'ru': 'Все направления eSIM'});

  String get searchTravel =>
      _t(const {'en': 'Where are we traveling?', 'ru': 'Куда путешествуем?'});

  String get referralCode =>
      _t(const {'en': 'Referral code', 'ru': 'Реферальный код'});

  String get referralCodeOptional => _t(const {
    'en': 'Referral code (optional)',
    'ru': 'Реферальный код (необязательно)',
  });

  String get login => _t(const {'en': 'Log in', 'ru': 'Войти'});

  String get signup => _t(const {'en': 'Sign up', 'ru': 'Регистрация'});

  String get alreadyHaveAccount => _t(const {
    'en': 'Already have an account? Log in',
    'ru': 'Уже есть аккаунт? Войти',
  });

  String get noAccount => _t(const {
    'en': 'New here? Create an account',
    'ru': 'Нет аккаунта? Создать',
  });

  String get earnOneDollar => _t(const {
    'en': 'Earn \$1 for every friend who joins',
    'ru': 'Получайте \$1 за каждого друга',
  });

  String get yourReferralCode =>
      _t(const {'en': 'Your referral code', 'ru': 'Ваш реферальный код'});

  String get referralExplain => _t(const {
    'en':
        'Share your code. When a friend signs up, you get \$1 credit to buy or top up an eSIM.',
    'ru':
        'Поделитесь кодом. Когда друг зарегистрируется, вы получите \$1 на покупку или пополнение eSIM.',
  });

  String get placeOrderNow =>
      _t(const {'en': 'Place order now', 'ru': 'Оформить заказ сейчас'});

  String youSave(String amount, String plan) => _t({
    'en': 'You save $amount with the $plan plan',
    'ru': 'Вы экономите $amount с тарифом на $plan',
  });

  String get popular => _t(const {'en': 'Popular', 'ru': 'Популярно'});

  String get bestValue => _t(const {'en': 'Best value', 'ru': 'Выгодно'});

  String get topUp => _t(const {'en': 'Top-up', 'ru': 'Пополнить'});

  String get showQr => _t(const {'en': 'Show QR', 'ru': 'Показать QR'});

  String get tariff => _t(const {'en': 'Tariff', 'ru': 'Тариф'});

  String get daysRemaining =>
      _t(const {'en': 'Days remaining', 'ru': 'Осталось дней'});

  String get activatedOn => _t(const {'en': 'Activated', 'ru': 'Активирован'});

  String get available => _t(const {'en': 'Available', 'ru': 'Доступно'});

  String get networkType => _t(const {'en': 'Network type', 'ru': 'Тип сети'});

  String get upTo5g => _t(const {'en': 'Up to 5G', 'ru': 'До 5G'});

  String get planType => _t(const {'en': 'Plan type', 'ru': 'Тип плана'});

  String get dataOnly => _t(const {'en': 'Data', 'ru': 'Данные'});

  String get copyCode => _t(const {'en': 'Copy code', 'ru': 'Скопировать код'});

  String get codeCopied =>
      _t(const {'en': 'Referral code copied', 'ru': 'Код скопирован'});

  String get successfulReferrals =>
      _t(const {'en': 'Successful referrals', 'ru': 'Успешные приглашения'});

  String get useCredit => _t(const {
    'en': 'Use eSIMore credit',
    'ru': 'Использовать кредит eSIMore',
  });

  String get creditApplied => _t(const {
    'en': 'Credit applied to this order',
    'ru': 'Кредит применён к заказу',
  });

  String get fullName => _t(const {'en': 'Full name', 'ru': 'Имя'});

  String get password => _t(const {'en': 'Password', 'ru': 'Пароль'});

  String get emailLabel => _t(const {'en': 'Email', 'ru': 'Email'});

  String get welcomeBack =>
      _t(const {'en': 'Welcome back', 'ru': 'С возвращением'});

  String get createAccount =>
      _t(const {'en': 'Create your account', 'ru': 'Создайте аккаунт'});

  String get welcomeToApp =>
      _t(const {'en': 'Welcome to eSIMo', 'ru': 'Добро пожаловать в eSIMo'});

  String get continueWithGoogle =>
      _t(const {'en': 'Continue with Google', 'ru': 'Продолжить с Google'});

  String get continueWithApple =>
      _t(const {'en': 'Continue with Apple', 'ru': 'Продолжить с Apple'});

  String get continueWithFacebook =>
      _t(const {'en': 'Continue with Facebook', 'ru': 'Продолжить с Facebook'});

  String get continueWithEmail =>
      _t(const {'en': 'Continue with email', 'ru': 'Продолжить с email'});

  String get enterVerificationCode => _t(const {
    'en': 'Enter verification code',
    'ru': 'Введите код подтверждения',
  });

  String otpSentTo(String email) => _t({
    'en': 'We sent a 6-digit code to $email',
    'ru': 'Мы отправили 6-значный код на $email',
  });

  String get enterSixDigitCode =>
      _t(const {'en': 'Enter the 6-digit code', 'ru': 'Введите 6-значный код'});

  String get verifyOtp => _t(const {'en': 'Verify', 'ru': 'Подтвердить'});

  String get resendCode =>
      _t(const {'en': 'Resend code', 'ru': 'Отправить код снова'});

  String resendCodeIn(int seconds) => _t({
    'en': 'Resend code in ${seconds}s',
    'ru': 'Отправить код снова через $seconds с',
  });

  String get otpResent => _t(const {
    'en': 'A new code was sent to your email',
    'ru': 'Новый код отправлен на ваш email',
  });

  String get lastUsed => _t(const {'en': 'Last Used', 'ru': 'Недавно'});

  String get orDivider => _t(const {'en': 'OR', 'ru': 'ИЛИ'});

  String get authTerms => _t(const {
    'en':
        'By continuing, you agree to our Terms & Conditions and Privacy Policy.',
    'ru':
        'Продолжая, вы соглашаетесь с Условиями использования и Политикой конфиденциальности.',
  });

  String get saveChanges => _t(const {'en': 'Save', 'ru': 'Сохранить'});

  String get profileUpdated =>
      _t(const {'en': 'Profile updated', 'ru': 'Профиль обновлён'});

  String get editProfile =>
      _t(const {'en': 'Edit profile', 'ru': 'Редактировать профиль'});

  String get buy => _t(const {'en': 'Buy', 'ru': 'Купить'});

  String get activeTab => _t(const {'en': 'Active', 'ru': 'Активные'});

  String get completedTab => _t(const {'en': 'Completed', 'ru': 'Завершённые'});

  String get noActiveEsims =>
      _t(const {'en': 'No active eSIMs', 'ru': 'Нет активных eSIM'});

  String get noCompletedEsims =>
      _t(const {'en': 'No completed eSIMs', 'ru': 'Нет завершённых eSIM'});

  String get packageDetails =>
      _t(const {'en': 'Plan details', 'ru': 'Детали тарифа'});

  String get bonusBalance =>
      _t(const {'en': 'My bonus balance', 'ru': 'Мой бонусный баланс'});

  String get shareCode =>
      _t(const {'en': 'Share code', 'ru': 'Поделиться кодом'});

  String get emailVerified => _t(const {
    'en': 'Email address verified',
    'ru': 'Адрес электронной почты подтверждён',
  });

  String get account => _t(const {'en': 'Account', 'ru': 'Учётная запись'});

  String get savedCards =>
      _t(const {'en': 'Saved cards', 'ru': 'Сохранённые карты'});

  String get notificationSettings =>
      _t(const {'en': 'Notification settings', 'ru': 'Настройки уведомлений'});

  String get helpCenter =>
      _t(const {'en': 'Help center', 'ru': 'Справочный центр'});

  String get faq => _t(const {
    'en': 'Frequently asked questions',
    'ru': 'Часто задаваемые вопросы',
  });

  String get additionalInfo => _t(const {
    'en': 'Additional information',
    'ru': 'Дополнительная информация',
  });

  String get accountInformation =>
      _t(const {'en': 'Account Information', 'ru': 'Информация аккаунта'});

  String get updateInformation =>
      _t(const {'en': 'Update Information', 'ru': 'Обновить данные'});

  String get changePassword =>
      _t(const {'en': 'Change password', 'ru': 'Сменить пароль'});

  String get currentPassword =>
      _t(const {'en': 'Current password', 'ru': 'Текущий пароль'});

  String get newPassword =>
      _t(const {'en': 'New password', 'ru': 'Новый пароль'});

  String get deleteAccount =>
      _t(const {'en': 'Delete Account', 'ru': 'Удалить аккаунт'});

  String get deleteAccountHint => _t(const {
    'en':
        'Delete your account permanently and all associated information from eSIMo servers.',
    'ru': 'Удалить аккаунт и все связанные данные с серверов eSIMo навсегда.',
  });

  String get deleteAccountConfirm => _t(const {
    'en': 'This cannot be undone. Delete your account?',
    'ru': 'Это нельзя отменить. Удалить аккаунт?',
  });

  String get passwordChanged =>
      _t(const {'en': 'Password updated', 'ru': 'Пароль обновлён'});

  String get balance => _t(const {
    'en': 'Balance',
    'ru': 'Баланс',
  });

  String get addMoney => _t(const {
    'en': 'Add money',
    'ru': 'Пополнить баланс',
  });

  String get useBalance => _t(const {
    'en': 'Use balance',
    'ru': 'Использовать баланс',
  });

  String get forPurchases => _t(const {
    'en': 'For purchases',
    'ru': 'Для покупок',
  });

  String get goToStore => _t(const {
    'en': 'Go to store',
    'ru': 'В магазин',
  });

  String get getBalance => _t(const {
    'en': 'Get balance',
    'ru': 'Получить баланс',
  });

  String get inviteFriends => _t(const {
    'en': 'Invite friends',
    'ru': 'Пригласить друзей',
  });

  String get inviteNow => _t(const {
    'en': 'Invite now',
    'ru': 'Пригласить',
  });

  String get transactionHistory => _t(const {
    'en': 'Transaction history',
    'ru': 'История операций',
  });

  String get noTransactions => _t(const {
    'en': 'No transactions yet',
    'ru': 'Операций пока нет',
  });

  String get amount => _t(const {
    'en': 'Amount',
    'ru': 'Сумма',
  });

  String get paymentFailed => _t(const {
    'en': 'Payment failed. Please try again.',
    'ru': 'Оплата не прошла. Попробуйте ещё раз.',
  });

  String get continueToPayment => _t(const {
    'en': 'Continue to payment',
    'ru': 'Перейти к оплате',
  });

  String get preparingPayment => _t(const {
    'en': 'Preparing your payment…',
    'ru': 'Подготавливаем оплату…',
  });

  String get waitingForPayment => _t(const {
    'en': 'Choose a payment method and pay on the Paysera page. Your balance is updated after the payment is confirmed.',
    'ru': 'Выберите способ оплаты и оплатите на странице Paysera. Баланс обновится после подтверждения оплаты.',
  });

  String get openPaymentPage => _t(const {
    'en': 'Open payment page',
    'ru': 'Открыть страницу оплаты',
  });

  String get paymentPageNotOpened => _t(const {
    'en': 'Could not open the payment page.',
    'ru': 'Не удалось открыть страницу оплаты.',
  });

  String get paymentCancelled => _t(const {
    'en': 'The payment was cancelled. Nothing was added to your balance.',
    'ru': 'Оплата отменена. Баланс не изменился.',
  });

  String get signInToAddMoney => _t(const {
    'en': 'Sign in to add money.',
    'ru': 'Войдите, чтобы пополнить баланс.',
  });

  String get done => _t(const {
    'en': 'Done',
    'ru': 'Готово',
  });

  String get tryAgain => _t(const {
    'en': 'Try again',
    'ru': 'Попробовать снова',
  });

  String get deviceSupportsEsim => _t(const {
    'en': 'Your device supports eSIM',
    'ru': 'Ваше устройство поддерживает eSIM',
  });

  String get deviceMayNotSupportEsim => _t(const {
    'en': 'Your device may not support eSIM. Please check before buying',
    'ru': 'Ваше устройство может не поддерживать eSIM. Проверьте перед покупкой',
  });

  String get deviceMayNotSupportEsimShort => _t(const {
    'en': 'Your device may not support eSIM',
    'ru': 'Ваше устройство может не поддерживать eSIM',
  });

  String get checkEsimSupport => _t(const {
    'en': 'Check eSIM support',
    'ru': 'Проверить поддержку eSIM',
  });

  String get listOfEsimPhones => _t(const {
    'en': 'List of eSIM phones',
    'ru': 'Список телефонов с eSIM',
  });

  String get supportedDevices => _t(const {
    'en': 'Supported devices',
    'ru': 'Устройства с eSIM',
  });

  String get howToCheckEsim => _t(const {
    'en': 'How to check your phone',
    'ru': 'Как проверить телефон',
  });

  String get checkEsimDial => _t(const {
    'en': 'Dial *#06#. If you see an EID number, your phone has eSIM.',
    'ru': 'Наберите *#06#. Если отображается номер EID, в телефоне есть eSIM.',
  });

  String get checkEsimIphone => _t(const {
    'en': 'iPhone: open Settings → Cellular and look for “Add eSIM”.',
    'ru': 'iPhone: откройте «Настройки» → «Сотовая связь» и найдите «Добавить eSIM».',
  });

  String get checkEsimAndroid => _t(const {
    'en': 'Android: open Settings → Network & internet → SIMs and look for “Add eSIM”. Menu names vary by brand.',
    'ru': 'Android: откройте «Настройки» → «Сеть и интернет» → «SIM-карты» и найдите «Добавить eSIM». Названия меню зависят от марки.',
  });

  String get beforeYouBuy => _t(const {
    'en': 'Before you buy',
    'ru': 'Перед покупкой',
  });

  String get esimLimitHardware => _t(const {
    'en': 'The check shows that your phone has eSIM hardware. It does not guarantee that a specific eSIM can be installed.',
    'ru': 'Проверка показывает, что в телефоне есть модуль eSIM. Она не гарантирует установку конкретного профиля.',
  });

  String get esimLimitCarrierLock => _t(const {
    'en': 'Your phone must be unlocked. We cannot detect a carrier lock, so ask your carrier if you are not sure.',
    'ru': 'Телефон не должен быть привязан к оператору. Мы не можем определить блокировку, поэтому при сомнениях уточните у своего оператора.',
  });

  String get esimLimitChina => _t(const {
    'en': 'iPhones are checked by model. Many iPhones from mainland China have two physical SIM slots and no eSIM, so the result may be wrong.',
    'ru': 'iPhone проверяется по модели. Многие iPhone из материкового Китая имеют два слота для физических SIM и не имеют eSIM, поэтому результат может быть неверным.',
  });

  String get esimLimitRegion => _t(const {
    'en': 'This list shows common models. Some versions sold in certain countries do not have eSIM.',
    'ru': 'В списке указаны распространённые модели. В некоторых странах продаются версии без eSIM.',
  });

  String moneyAdded(String amount) => _t({
    'en': '$amount added to your balance',
    'ru': 'Баланс пополнен на $amount',
  });

  String amountRange(String min, String max) =>
      _t({'en': 'From $min to $max', 'ru': 'От $min до $max'});

  String get accountSettings => _t(const {
    'en': 'Account settings',
    'ru': 'Настройки аккаунта',
  });

  String get addEmail => _t(const {
    'en': 'Add email',
    'ru': 'Добавить email',
  });

  String get instructions => _t(const {
    'en': 'Instructions',
    'ru': 'Инструкции',
  });

  String get noInstructions => _t(const {
    'en': 'No instructions yet',
    'ru': 'Инструкций пока нет',
  });

  String get instructionsNotLoaded => _t(const {
    'en': 'Could not load the instructions.',
    'ru': 'Не удалось загрузить инструкции.',
  });

  String get videoCannotPlay => _t(const {
    'en': 'This video cannot be played in the app.',
    'ru': 'Это видео нельзя воспроизвести в приложении.',
  });

  String get openInYoutube => _t(const {
    'en': 'Open in YouTube',
    'ru': 'Открыть в YouTube',
  });

  String get helpAndContact => _t(const {
    'en': 'Help & contact us',
    'ru': 'Помощь и контакты',
  });

  String get termsAndConditions => _t(const {
    'en': 'Terms & Conditions',
    'ru': 'Условия использования',
  });

  String get previousPage => _t(const {
    'en': 'Prev',
    'ru': 'Назад',
  });

  String get referAFriend => _t(const {
    'en': 'Refer a friend',
    'ru': 'Пригласить друга',
  });

  String get referBannerTitle => _t(const {
    'en': 'Refer a friend, earn rewards 🎉',
    'ru': 'Пригласите друга и получите бонус 🎉',
  });

  String get shareYourCode => _t(const {
    'en': 'Share your referral code',
    'ru': 'Поделитесь реферальным кодом',
  });

  String get shareReferralCodeAction => _t(const {
    'en': 'Share referral code',
    'ru': 'Поделиться кодом',
  });

  String get inviteFromContacts => _t(const {
    'en': 'Invite from contacts',
    'ru': 'Пригласить из контактов',
  });

  String get secureCheckout =>
      _t(const {'en': 'Secure Checkout', 'ru': 'Безопасная оплата'});

  String get applyPromoCode =>
      _t(const {'en': 'Apply a Promo Code', 'ru': 'Промокод'});

  String get enterCode => _t(const {'en': 'Enter code', 'ru': 'Введите код'});

  String get apply => _t(const {'en': 'Apply', 'ru': 'Применить'});

  String get useBonusBalance =>
      _t(const {'en': 'Use Bonus Balance', 'ru': 'Использовать бонус'});

  String availableBalance(String amount) =>
      _t({'en': 'Available: $amount', 'ru': 'Доступно: $amount'});

  String get bonusShortfall => _t(const {
    'en':
        'Your balance is insufficient to pay the full price. The remaining amount will be billed to the payment method of your choice.',
    'ru':
        'Баланса не хватает на полную сумму. Остаток будет списан выбранным способом оплаты.',
  });

  String get addNewCard =>
      _t(const {'en': 'Add a New Card', 'ru': 'Добавить карту'});

  String get checkout => _t(const {'en': 'Checkout', 'ru': 'Оплатить'});

  String amountToPay(String amount) =>
      _t({'en': 'Amount to be paid\n$amount', 'ru': 'К оплате\n$amount'});

  String get choosePaymentOption => _t(const {
    'en': 'Choose how to pay',
    'ru': 'Выберите способ оплаты',
  });

  String get applePayHint => _t(const {
    'en': 'Tap Apple Pay on the next page',
    'ru': 'Нажмите Apple Pay на следующей странице',
  });

  String get cardPayment => _t(const {
    'en': 'Card payment',
    'ru': 'Оплата картой',
  });

  String get cardPaymentHint => _t(const {
    'en': 'Enter your card on the secure Paysera page',
    'ru': 'Введите данные карты на защищённой странице Paysera',
  });

  String get paymentComingSoon => _t(const {
    'en': 'Card payments will be available soon.',
    'ru': 'Оплата картой скоро будет доступна.',
  });

  String get continueWithBonus =>
      _t(const {'en': 'Continue with bonus', 'ru': 'Продолжить с бонусом'});

  String get bonusCoversFull => _t(const {
    'en':
        'Your bonus covers this plan. Continue to place the order — no payment gateway needed.',
    'ru': 'Бонуса хватает на этот тариф. Оформите заказ без платёжного шлюза.',
  });

  String get faqsTitle => _t(const {'en': 'FAQs', 'ru': 'Частые вопросы'});

  String get liveChat => _t(const {'en': 'Live chat', 'ru': 'Чат поддержки'});

  String get typeMessage =>
      _t(const {'en': 'Type a message…', 'ru': 'Напишите сообщение…'});

  String get onlineNow => _t(const {'en': 'Online', 'ru': 'Онлайн'});

  String get friendJoined => _t(const {
    'en': 'joined with your code · \$1 credit',
    'ru': 'присоединился по вашему коду · \$1',
  });

  String get simulateReferral => _t(const {
    'en': 'A friend just signed up',
    'ru': 'Друг только что зарегистрировался',
  });

  String get phone => _t(const {
    'ru': 'Телефон',
    'tj': 'Телефон',
    'en': 'Phone',
    'es': 'Teléfono',
    'de': 'Telefon',
    'fr': 'Téléphone',
    'ar': 'الهاتف',
  });

  String get profile => _t(const {
    'ru': 'Профиль',
    'tj': 'Профил',
    'en': 'Profile',
    'es': 'Perfil',
    'de': 'Profil',
    'fr': 'Profil',
    'ar': 'الملف',
  });

  String hi(String name) => _t({
    'ru': 'Привет, $name',
    'tj': 'Салом, $name',
    'en': 'Hi, $name',
    'es': 'Hola, $name',
    'de': 'Hallo, $name',
    'fr': 'Bonjour, $name',
    'ar': 'مرحباً، $name',
  });

  String get whereHeading => _t(const {
    'ru': 'Куда направляетесь?',
    'tj': 'Ба куҷо меравед?',
    'en': 'Where are you headed?',
    'es': '¿A dónde vas?',
    'de': 'Wohin geht die Reise?',
    'fr': 'Où allez-vous ?',
    'ar': 'إلى أين تتجه؟',
  });

  String get searchHint => _t(const {
    'ru': 'Поиск страны или региона',
    'tj': 'Ҷустуҷӯи кишвар ё минтақа',
    'en': 'Search country or region',
    'es': 'Buscar país o región',
    'de': 'Land oder Region suchen',
    'fr': 'Rechercher un pays ou une région',
    'ar': 'ابحث عن دولة أو منطقة',
  });

  String get searchDestinations => _t(const {
    'ru': 'Поиск направлений',
    'tj': 'Ҷустуҷӯи самтҳо',
    'en': 'Search destinations',
    'es': 'Buscar destinos',
    'de': 'Ziele suchen',
    'fr': 'Rechercher des destinations',
    'ar': 'البحث عن الوجهات',
  });

  String get local => _t(const {
    'ru': 'Локальные',
    'tj': 'Маҳаллӣ',
    'en': 'Local',
    'es': 'Local',
    'de': 'Lokal',
    'fr': 'Local',
    'ar': 'محلي',
  });

  String get regional => _t(const {
    'ru': 'Региональные',
    'tj': 'Минтақавӣ',
    'en': 'Regional',
    'es': 'Regional',
    'de': 'Regional',
    'fr': 'Régional',
    'ar': 'إقليمي',
  });

  String get global => _t(const {
    'ru': 'Глобальные',
    'tj': 'Глобалӣ',
    'en': 'Global',
    'es': 'Global',
    'de': 'Global',
    'fr': 'Mondial',
    'ar': 'عالمي',
  });

  String get popularDestinations => _t(const {
    'ru': 'Популярные направления',
    'tj': 'Самтҳои машҳур',
    'en': 'Popular destinations',
    'es': 'Destinos populares',
    'de': 'Beliebte Ziele',
    'fr': 'Destinations populaires',
    'ar': 'وجهات شائعة',
  });

  String get regionalBundles => _t(const {
    'ru': 'Региональные пакеты',
    'tj': 'Бастаҳои минтақавӣ',
    'en': 'Regional bundles',
    'es': 'Paquetes regionales',
    'de': 'Regionale Pakete',
    'fr': 'Forfaits régionaux',
    'ar': 'باقات إقليمية',
  });

  String get allDestinations => _t(const {
    'ru': 'Все направления',
    'tj': 'Ҳамаи самтҳо',
    'en': 'All destinations',
    'es': 'Todos los destinos',
    'de': 'Alle Ziele',
    'fr': 'Toutes les destinations',
    'ar': 'جميع الوجهات',
  });

  String get howItWorks => _t(const {
    'ru': 'Как это работает',
    'tj': 'Чӣ тавр кор мекунад',
    'en': 'How it works',
    'es': 'Cómo funciona',
    'de': 'So funktioniert’s',
    'fr': 'Comment ça marche',
    'ar': 'كيف يعمل',
  });

  String get stepDownload => _t(const {
    'ru': 'Скачать',
    'tj': 'Боргирӣ',
    'en': 'Download',
    'es': 'Descargar',
    'de': 'Herunterladen',
    'fr': 'Télécharger',
    'ar': 'تنزيل',
  });

  String get stepPickPlan => _t(const {
    'ru': 'Выбрать тариф',
    'tj': 'Интихоби нақша',
    'en': 'Pick plan',
    'es': 'Elegir plan',
    'de': 'Tarif wählen',
    'fr': 'Choisir un forfait',
    'ar': 'اختر الباقة',
  });

  String get stepInstall => _t(const {
    'ru': 'Установить',
    'tj': 'Насб',
    'en': 'Install',
    'es': 'Instalar',
    'de': 'Installieren',
    'fr': 'Installer',
    'ar': 'تثبيت',
  });

  String get installEsimTitle => _t(const {
    'en': 'Installing eSIM',
    'ru': 'Установка eSIM',
    'tj': 'Насби eSIM',
    'es': 'Instalando eSIM',
    'de': 'eSIM installieren',
    'fr': 'Installation eSIM',
    'ar': 'تثبيت eSIM',
  });

  String get scanWithDeviceCamera => _t(const {
    'en': 'Scan with your device camera',
    'ru': 'Отсканируйте камерой устройства',
    'tj': 'Бо камераи дастгоҳ скан кунед',
    'es': 'Escanea con la cámara del dispositivo',
    'de': 'Mit der Gerätekamera scannen',
    'fr': 'Scannez avec l’appareil photo',
    'ar': 'امسح بكاميرا جهازك',
  });

  String get scanQrPath => _t(const {
    'en': 'Settings → Cellular → Add eSIM → Use QR Code',
    'ru': 'Настройки → Сотовая связь → Добавить eSIM → Использовать QR-код',
    'tj': 'Танзимот → Алоқаи мобилӣ → Иловаи eSIM → QR-код',
    'es': 'Ajustes → Datos móviles → Añadir eSIM → Usar código QR',
    'de': 'Einstellungen → Mobilfunk → eSIM hinzufügen → QR-Code',
    'fr': 'Réglages → Données cellulaires → Ajouter eSIM → QR',
    'ar': 'الإعدادات → خلوي → إضافة eSIM → رمز QR',
  });

  String get installManually => _t(const {
    'en': 'Install manually',
    'ru': 'Установить вручную',
    'tj': 'Дастӣ насб кунед',
    'es': 'Instalar manualmente',
    'de': 'Manuell installieren',
    'fr': 'Installer manuellement',
    'ar': 'تثبيت يدوي',
  });

  String get manualStep1 => _t(const {
    'en': 'Settings → Cellular / Mobile Data',
    'ru': 'Настройки → Сотовая связь / Мобильные данные',
    'tj': 'Танзимот → Алоқаи мобилӣ',
    'es': 'Ajustes → Datos móviles',
    'de': 'Einstellungen → Mobilfunk',
    'fr': 'Réglages → Données cellulaires',
    'ar': 'الإعدادات → بيانات الجوال',
  });

  String get manualStep2 => _t(const {
    'en': 'Tap “Add eSIM” or “Add Cellular Plan”',
    'ru': 'Нажмите «Добавить eSIM» или «Добавить тариф»',
    'tj': '«Иловаи eSIM»-ро пахш кунед',
    'es': 'Pulsa “Añadir eSIM” o “Añadir plan”',
    'de': 'Tippe auf „eSIM hinzufügen“',
    'fr': 'Touchez « Ajouter une eSIM »',
    'ar': 'اضغط «إضافة eSIM»',
  });

  String get manualStep3 => _t(const {
    'en': 'Choose “Enter Details Manually”',
    'ru': 'Выберите «Ввести данные вручную»',
    'tj': '«Дастӣ ворид кардан»-ро интихоб кунед',
    'es': 'Elige “Introducir datos manualmente”',
    'de': '„Details manuell eingeben“ wählen',
    'fr': 'Choisissez « Saisir les informations »',
    'ar': 'اختر «إدخال التفاصيل يدويًا»',
  });

  String get activationCodeLabel => _t(const {
    'en': 'Activation code:',
    'ru': 'Код активации:',
    'tj': 'Рамзи фаъолсозӣ:',
    'es': 'Código de activación:',
    'de': 'Aktivierungscode:',
    'fr': 'Code d’activation :',
    'ar': 'رمز التفعيل:',
  });

  String get iccidLabel => _t(const {
    'en': 'ICCID:',
    'ru': 'ICCID:',
    'tj': 'ICCID:',
    'es': 'ICCID:',
    'de': 'ICCID:',
    'fr': 'ICCID :',
    'ar': 'ICCID:',
  });

  String get installWarning => _t(const {
    'en':
        'Requires an unlocked eSIM-compatible device. Keep this QR code until activation succeeds.',
    'ru':
        'Требуется разблокированное устройство с поддержкой eSIM. Сохраняйте этот QR-код до успешной активации.',
    'tj':
        'Дастгоҳи кушода бо дастгирии eSIM лозим аст. Ин QR-ро то фаъолшавӣ нигоҳ доред.',
    'es':
        'Se necesita un dispositivo desbloqueado compatible con eSIM. Conserva este QR hasta activar.',
    'de':
        'Ein entsperrtes eSIM-Gerät ist erforderlich. Bewahre den QR-Code bis zur Aktivierung auf.',
    'fr':
        'Un appareil déverrouillé compatible eSIM est requis. Conservez ce QR jusqu’à l’activation.',
    'ar': 'يلزم جهاز مفتوح يدعم eSIM. احتفظ برمز QR حتى نجاح التفعيل.',
  });

  String get iveInstalledEsim => _t(const {
    'en': 'I’ve installed the eSIM',
    'ru': 'Я установил(а) eSIM',
    'tj': 'eSIM-ро насб кардам',
    'es': 'Ya instalé la eSIM',
    'de': 'Ich habe die eSIM installiert',
    'fr': 'J’ai installé l’eSIM',
    'ar': 'لقد ثبّتُ eSIM',
  });

  String get installEsimDirect => _t(const {
    'en': 'Install eSIM',
    'ru': 'Установить eSIM',
    'tj': 'Насби eSIM',
    'es': 'Instalar eSIM',
    'de': 'eSIM installieren',
    'fr': 'Installer l’eSIM',
    'ar': 'تثبيت eSIM',
  });

  String get installEsimDirectHint => _t(const {
    'en':
        'Your phone can add this eSIM in one tap. Confirm the system dialog to finish setup.',
    'ru':
        'Телефон может добавить эту eSIM в одно нажатие. Подтвердите системный диалог, чтобы завершить установку.',
    'tj': 'Телефони шумо метавонад ин eSIM-ро бо як пахш насб кунад.',
    'es':
        'Tu teléfono puede añadir esta eSIM con un toque. Confirma el diálogo del sistema.',
    'de':
        'Dein Telefon kann diese eSIM mit einem Tipp hinzufügen. Bestätige den Systemdialog.',
    'fr':
        'Votre téléphone peut ajouter cette eSIM en un tap. Confirmez la boîte de dialogue système.',
    'ar': 'يمكن لهاتفك إضافة eSIM هذه بنقرة واحدة. أكّد مربع حوار النظام.',
  });

  String get showQrInstead => _t(const {
    'en': 'Show QR code instead',
    'ru': 'Показать QR-код',
    'tj': 'QR-кодро нишон диҳед',
    'es': 'Mostrar código QR',
    'de': 'Stattdessen QR-Code zeigen',
    'fr': 'Afficher le QR code',
    'ar': 'عرض رمز QR',
  });

  String get directInstallFailed => _t(const {
    'en': 'Could not install the eSIM automatically. Use the QR code instead.',
    'ru': 'Не удалось установить eSIM автоматически. Используйте QR-код.',
    'tj': 'eSIM ба таври худкор насб нашуд. QR-кодро истифода баред.',
    'es': 'No se pudo instalar la eSIM. Usa el código QR.',
    'de':
        'Die eSIM konnte nicht automatisch installiert werden. Nutze den QR-Code.',
    'fr': 'Impossible d’installer l’eSIM automatiquement. Utilisez le QR code.',
    'ar': 'تعذّر تثبيت eSIM تلقائيًا. استخدم رمز QR.',
  });

  String get doThisLater => _t(const {
    'en': 'Do this later',
    'ru': 'Сделать позже',
    'tj': 'Баъдтар',
    'es': 'Hacerlo después',
    'de': 'Später',
    'fr': 'Plus tard',
    'ar': 'لاحقاً',
  });

  String get copiedToClipboard => _t(const {
    'en': 'Copied to clipboard',
    'ru': 'Скопировано',
    'tj': 'Нусха бардошта шуд',
    'es': 'Copiado',
    'de': 'Kopiert',
    'fr': 'Copié',
    'ar': 'تم النسخ',
  });

  String get esimMarkedInstalled => _t(const {
    'en': 'eSIM marked as installed',
    'ru': 'eSIM отмечена как установленная',
    'tj': 'eSIM насбшуда қайд шуд',
    'es': 'eSIM marcada como instalada',
    'de': 'eSIM als installiert markiert',
    'fr': 'eSIM marquée comme installée',
    'ar': 'تم تعليم eSIM كمثبّتة',
  });

  String get stepConnect => _t(const {
    'ru': 'Подключиться',
    'tj': 'Пайваст',
    'en': 'Connect',
    'es': 'Conectar',
    'de': 'Verbinden',
    'fr': 'Se connecter',
    'ar': 'الاتصال',
  });

  String get seeAll => _t(const {
    'ru': 'Все',
    'tj': 'Ҳама',
    'en': 'See all',
    'es': 'Ver todo',
    'de': 'Alle',
    'fr': 'Tout voir',
    'ar': 'عرض الكل',
  });

  String fromPrice(String price) => _t({
    'ru': 'от $price',
    'tj': 'аз $price',
    'en': 'from $price',
    'es': 'desde $price',
    'de': 'ab $price',
    'fr': 'à partir de $price',
    'ar': 'من $price',
  });

  String get noNotifications => _t(const {
    'ru': 'Нет новых уведомлений',
    'tj': 'Огоҳии нав нест',
    'en': 'No new notifications',
    'es': 'No hay notificaciones nuevas',
    'de': 'Keine neuen Benachrichtigungen',
    'fr': 'Aucune nouvelle notification',
    'ar': 'لا توجد إشعارات جديدة',
  });

  String noMatches(String query) => _t({
    'ru': 'Ничего не найдено по «$query»',
    'tj': 'Барои «$query» ҳеҷ чиз ёфт нашуд',
    'en': 'No matches for “$query”',
    'es': 'Sin resultados para “$query”',
    'de': 'Keine Treffer für „$query“',
    'fr': 'Aucun résultat pour « $query »',
    'ar': 'لا نتائج لـ «$query»',
  });

  String get language => _t(const {
    'ru': 'Язык',
    'tj': 'Забон',
    'en': 'Language',
    'es': 'Idioma',
    'de': 'Sprache',
    'fr': 'Langue',
    'ar': 'اللغة',
  });

  String get languageCurrency => _t(const {
    'ru': 'Язык / Валюта',
    'tj': 'Забон / Асъор',
    'en': 'Language / Currency',
    'es': 'Idioma / Moneda',
    'de': 'Sprache / Währung',
    'fr': 'Langue / Devise',
    'ar': 'اللغة / العملة',
  });

  String get darkMode => _t(const {
    'ru': 'Тёмная тема',
    'tj': 'Мавзӯи торик',
    'en': 'Dark mode',
    'es': 'Modo oscuro',
    'de': 'Dunkler Modus',
    'fr': 'Mode sombre',
    'ar': 'الوضع الداكن',
  });

  String get logOut => _t(const {
    'ru': 'Выйти',
    'tj': 'Баромадан',
    'en': 'Log out',
    'es': 'Cerrar sesión',
    'de': 'Abmelden',
    'fr': 'Se déconnecter',
    'ar': 'تسجيل الخروج',
  });

  String get edit => _t(const {
    'ru': 'Изменить',
    'tj': 'Таҳрир',
    'en': 'Edit',
    'es': 'Editar',
    'de': 'Bearbeiten',
    'fr': 'Modifier',
    'ar': 'تعديل',
  });

  String get cashbackBalance => _t(const {
    'ru': 'Кэшбэк баланс',
    'tj': 'Баланси кэшбэк',
    'en': 'Cashback balance',
    'es': 'Saldo de cashback',
    'de': 'Cashback-Guthaben',
    'fr': 'Solde cashback',
    'ar': 'رصيد الاسترداد',
  });

  String get withdraw => _t(const {
    'ru': 'Вывести',
    'tj': 'Гирифтан',
    'en': 'Withdraw',
    'es': 'Retirar',
    'de': 'Auszahlen',
    'fr': 'Retirer',
    'ar': 'سحب',
  });

  String get useAsCredit => _t(const {
    'ru': 'Как кредит',
    'tj': 'Ҳамчун кредит',
    'en': 'Use as credit',
    'es': 'Usar como crédito',
    'de': 'Als Guthaben nutzen',
    'fr': 'Utiliser comme crédit',
    'ar': 'استخدام كرصيد',
  });

  String get paymentMethods => _t(const {
    'ru': 'Способы оплаты',
    'tj': 'Усулҳои пардохт',
    'en': 'Payment methods',
    'es': 'Métodos de pago',
    'de': 'Zahlungsmethoden',
    'fr': 'Moyens de paiement',
    'ar': 'طرق الدفع',
  });

  String get orderHistory => _t(const {
    'ru': 'История заказов',
    'tj': 'Таърихи фармоишҳо',
    'en': 'Order history',
    'es': 'Historial de pedidos',
    'de': 'Bestellverlauf',
    'fr': 'Historique des commandes',
    'ar': 'سجل الطلبات',
  });

  String get notifications => _t(const {
    'ru': 'Уведомления',
    'tj': 'Огоҳиҳо',
    'en': 'Notifications',
    'es': 'Notificaciones',
    'de': 'Benachrichtigungen',
    'fr': 'Notifications',
    'ar': 'الإشعارات',
  });

  String get helpSupport => _t(const {
    'ru': 'Помощь и поддержка 24/7',
    'tj': 'Кӯмак ва дастгирии 24/7',
    'en': 'Help & 24/7 Support',
    'es': 'Ayuda y soporte 24/7',
    'de': 'Hilfe & Support 24/7',
    'fr': 'Aide et support 24/7',
    'ar': 'المساعدة والدعم على مدار الساعة',
  });

  String get privacyPolicy => _t(const {
    'ru': 'Политика конфиденциальности',
    'tj': 'Сиёсати махфият',
    'en': 'Privacy Policy',
    'es': 'Política de privacidad',
    'de': 'Datenschutzrichtlinie',
    'fr': 'Politique de confidentialité',
    'ar': 'سياسة الخصوصية',
  });

  String get chooseLanguage => _t(const {
    'ru': 'Выберите язык',
    'tj': 'Забонро интихоб кунед',
    'en': 'Choose language',
    'es': 'Elegir idioma',
    'de': 'Sprache wählen',
    'fr': 'Choisir la langue',
    'ar': 'اختر اللغة',
  });

  String get networks => _t(const {
    'ru': 'сети',
    'tj': 'шабакаҳо',
    'en': 'networks',
    'es': 'redes',
    'de': 'Netze',
    'fr': 'réseaux',
    'ar': 'شبكات',
  });

  String get destinationsCount => _t(const {
    'ru': 'направлений',
    'tj': 'самтҳо',
    'en': 'destinations',
    'es': 'destinos',
    'de': 'Ziele',
    'fr': 'destinations',
    'ar': 'وجهات',
  });

  String get promoCashbackTitle => _t(const {
    'ru': 'Кэшбэк 10%',
    'tj': 'Кэшбэк 10%',
    'en': 'Get 10% cashback',
    'es': '10% de cashback',
    'de': '10% Cashback',
    'fr': '10 % de cashback',
    'ar': 'استرداد 10٪',
  });

  String get promoCashbackSubtitle => _t(const {
    'ru': 'На первую покупку eSIM в этом месяце',
    'tj': 'Ба хариди аввалини eSIM дар ин моҳ',
    'en': 'On your first eSIM purchase this month',
    'es': 'En tu primera compra de eSIM este mes',
    'de': 'Auf Ihren ersten eSIM-Kauf in diesem Monat',
    'fr': 'Sur votre premier achat eSIM ce mois-ci',
    'ar': 'على أول شراء eSIM هذا الشهر',
  });

  String get promoInviteTitle => _t(const {
    'ru': 'Пригласи друзей — \$3.50',
    'tj': 'Дӯстонро даъват кунед — \$3.50',
    'en': 'Invite friends, earn \$3.50',
    'es': 'Invita amigos, gana \$3.50',
    'de': 'Freunde einladen, \$3.50 verdienen',
    'fr': 'Invitez des amis, gagnez \$3.50',
    'ar': 'ادعُ أصدقاءك واحصل على \$3.50',
  });

  String get promoInviteSubtitle => _t(const {
    'ru': 'Поделитесь кодом — выигрывают оба',
    'tj': 'Рамзро мубодила кунед — ҳарду бурд мекунед',
    'en': 'Share your code and both of you win',
    'es': 'Comparte tu código y ambos ganan',
    'de': 'Teilen Sie Ihren Code – beide gewinnen',
    'fr': 'Partagez votre code, vous gagnez tous les deux',
    'ar': 'شارك رمزك ويفوز كلاكما',
  });

  String get promoTrialTitle => _t(const {
    'ru': 'Бесплатный пробный номер',
    'tj': 'Рақами озмоишии ройгон',
    'en': 'Free second number trial',
    'es': 'Prueba gratis de segundo número',
    'de': 'Kostenlose Zweitnummer-Testphase',
    'fr': 'Essai gratuit du second numéro',
    'ar': 'تجربة رقم ثانٍ مجانية',
  });

  String get promoTrialSubtitle => _t(const {
    'ru': '7 дней звонков за наш счёт',
    'tj': '7 рӯз кредити занг аз ҳисоби мо',
    'en': '7 days of calling credit on us',
    'es': '7 días de crédito de llamadas por nuestra cuenta',
    'de': '7 Tage Anrufguthaben auf uns',
    'fr': '7 jours de crédit d’appels offerts',
    'ar': '7 أيام رصيد مكالمات على حسابنا',
  });

  String countryName(String id) {
    const names = <String, Map<String, String>>{
      'jp': {
        'ru': 'Япония',
        'tj': 'Ҷопон',
        'en': 'Japan',
        'es': 'Japón',
        'de': 'Japan',
        'fr': 'Japon',
        'ar': 'اليابان',
      },
      'us': {
        'ru': 'США',
        'tj': 'ИМА',
        'en': 'United States',
        'es': 'Estados Unidos',
        'de': 'Vereinigte Staaten',
        'fr': 'États-Unis',
        'ar': 'الولايات المتحدة',
      },
      'gb': {
        'ru': 'Великобритания',
        'tj': 'Бритониё',
        'en': 'United Kingdom',
        'es': 'Reino Unido',
        'de': 'Vereinigtes Königreich',
        'fr': 'Royaume-Uni',
        'ar': 'المملكة المتحدة',
      },
      'fr': {
        'ru': 'Франция',
        'tj': 'Фаронса',
        'en': 'France',
        'es': 'Francia',
        'de': 'Frankreich',
        'fr': 'France',
        'ar': 'فرنسا',
      },
      'th': {
        'ru': 'Таиланд',
        'tj': 'Таиланд',
        'en': 'Thailand',
        'es': 'Tailandia',
        'de': 'Thailand',
        'fr': 'Thaïlande',
        'ar': 'تايلاند',
      },
      'ae': {
        'ru': 'ОАЭ',
        'tj': 'ИАЭ',
        'en': 'United Arab Emirates',
        'es': 'Emiratos Árabes Unidos',
        'de': 'Vereinigte Arabische Emirate',
        'fr': 'Émirats arabes unis',
        'ar': 'الإمارات',
      },
      'au': {
        'ru': 'Австралия',
        'tj': 'Австралия',
        'en': 'Australia',
        'es': 'Australia',
        'de': 'Australien',
        'fr': 'Australie',
        'ar': 'أستراليا',
      },
      'de': {
        'ru': 'Германия',
        'tj': 'Олмон',
        'en': 'Germany',
        'es': 'Alemania',
        'de': 'Deutschland',
        'fr': 'Allemagne',
        'ar': 'ألمانيا',
      },
      'it': {
        'ru': 'Италия',
        'tj': 'Италия',
        'en': 'Italy',
        'es': 'Italia',
        'de': 'Italien',
        'fr': 'Italie',
        'ar': 'إيطاليا',
      },
      'es': {
        'ru': 'Испания',
        'tj': 'Испания',
        'en': 'Spain',
        'es': 'España',
        'de': 'Spanien',
        'fr': 'Espagne',
        'ar': 'إسبانيا',
      },
      'kr': {
        'ru': 'Южная Корея',
        'tj': 'Кореяи Ҷанубӣ',
        'en': 'South Korea',
        'es': 'Corea del Sur',
        'de': 'Südkorea',
        'fr': 'Corée du Sud',
        'ar': 'كوريا الجنوبية',
      },
      'sg': {
        'ru': 'Сингапур',
        'tj': 'Сингапур',
        'en': 'Singapore',
        'es': 'Singapur',
        'de': 'Singapur',
        'fr': 'Singapour',
        'ar': 'سنغافورة',
      },
      'tr': {
        'ru': 'Турция',
        'tj': 'Туркия',
        'en': 'Turkey',
        'es': 'Turquía',
        'de': 'Türkei',
        'fr': 'Turquie',
        'ar': 'تركيا',
      },
      'br': {
        'ru': 'Бразилия',
        'tj': 'Бразилия',
        'en': 'Brazil',
        'es': 'Brasil',
        'de': 'Brasilien',
        'fr': 'Brésil',
        'ar': 'البرازيل',
      },
      'mx': {
        'ru': 'Мексика',
        'tj': 'Мексика',
        'en': 'Mexico',
        'es': 'México',
        'de': 'Mexiko',
        'fr': 'Mexique',
        'ar': 'المكسيك',
      },
      'in': {
        'ru': 'Индия',
        'tj': 'Ҳиндустон',
        'en': 'India',
        'es': 'India',
        'de': 'Indien',
        'fr': 'Inde',
        'ar': 'الهند',
      },
      'ca': {
        'ru': 'Канада',
        'tj': 'Канада',
        'en': 'Canada',
        'es': 'Canadá',
        'de': 'Kanada',
        'fr': 'Canada',
        'ar': 'كندا',
      },
      'nl': {
        'ru': 'Нидерланды',
        'tj': 'Нидерланд',
        'en': 'Netherlands',
        'es': 'Países Bajos',
        'de': 'Niederlande',
        'fr': 'Pays-Bas',
        'ar': 'هولندا',
      },
      'pt': {
        'ru': 'Португалия',
        'tj': 'Португалия',
        'en': 'Portugal',
        'es': 'Portugal',
        'de': 'Portugal',
        'fr': 'Portugal',
        'ar': 'البرتغال',
      },
      'id': {
        'ru': 'Индонезия',
        'tj': 'Индонезия',
        'en': 'Indonesia',
        'es': 'Indonesia',
        'de': 'Indonesien',
        'fr': 'Indonésie',
        'ar': 'إندونيسيا',
      },
      'ru': {
        'ru': 'Россия',
        'tj': 'Русия',
        'en': 'Russia',
        'es': 'Rusia',
        'de': 'Russland',
        'fr': 'Russie',
        'ar': 'روسيا',
      },
      'tj': {
        'ru': 'Таджикистан',
        'tj': 'Тоҷикистон',
        'en': 'Tajikistan',
        'es': 'Tayikistán',
        'de': 'Tadschikistan',
        'fr': 'Tadjikistan',
        'ar': 'طاجيكستان',
      },
      'uz': {
        'ru': 'Узбекистан',
        'tj': 'Ӯзбекистон',
        'en': 'Uzbekistan',
        'es': 'Uzbekistán',
        'de': 'Usbekistan',
        'fr': 'Ouzbékistan',
        'ar': 'أوزبكستان',
      },
      'kz': {
        'ru': 'Казахстан',
        'tj': 'Қазоқистон',
        'en': 'Kazakhstan',
        'es': 'Kazajistán',
        'de': 'Kasachstan',
        'fr': 'Kazakhstan',
        'ar': 'كازاخستان',
      },
      'eu': {
        'ru': 'Европа',
        'tj': 'Аврупо',
        'en': 'Europe',
        'es': 'Europa',
        'de': 'Europa',
        'fr': 'Europe',
        'ar': 'أوروبا',
      },
      'as': {
        'ru': 'Азия',
        'tj': 'Осиё',
        'en': 'Asia',
        'es': 'Asia',
        'de': 'Asien',
        'fr': 'Asie',
        'ar': 'آسيا',
      },
      'gl': {
        'ru': 'Весь мир',
        'tj': 'Тамоми ҷаҳон',
        'en': 'Global',
        'es': 'Global',
        'de': 'Weltweit',
        'fr': 'Mondial',
        'ar': 'عالمي',
      },
    };
    final map = names[id];
    if (map == null) return id.toUpperCase();
    return map[_l] ?? map['en'] ?? id;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['ru', 'tj', 'en', 'es', 'de', 'fr', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(AppLanguage.fromCode(locale.languageCode));
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
