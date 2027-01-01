import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../models/owned_esim.dart';
import 'country_names.dart';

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

  /// Language code the server expects. It uses the ISO code for Tajik.
  String get apiCode => this == AppLanguage.tj ? 'tg' : code;

  static AppLanguage fromCode(String code) {
    return AppLanguage.values.firstWhere(
      (l) => l.code == code,
      orElse: () => AppLanguage.en,
    );
  }
}

/// The chosen language. `main` starts it with the saved one.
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

  String get esimor => _t(const {
    'en': 'eSIMore',
    'ru': 'eSIMore',
    'tj': 'eSIMore',
    'es': 'eSIMore',
    'de': 'eSIMore',
    'fr': 'eSIMore',
    'ar': 'eSIMore',
  });

  String get shareAndEarn => _t(const {
    'en': 'Share and Earn',
    'ru': 'Поделиться и заработать',
    'tj': 'Мубодила ва даромад',
    'es': 'Comparte y gana',
    'de': 'Teilen und verdienen',
    'fr': 'Partagez et gagnez',
    'ar': 'شارك واربح',
  });

  String get popularEsim => _t(const {
    'en': 'Popular eSIM',
    'ru': 'Популярные eSIM',
    'tj': 'eSIM-ҳои маъмул',
    'es': 'eSIM populares',
    'de': 'Beliebte eSIMs',
    'fr': 'eSIM populaires',
    'ar': 'شرائح eSIM الشائعة',
  });

  String get allEsimDestinations => _t(const {
    'en': 'All eSIM destinations',
    'ru': 'Все направления eSIM',
    'tj': 'Ҳамаи самтҳои eSIM',
    'es': 'Todos los destinos eSIM',
    'de': 'Alle eSIM-Reiseziele',
    'fr': 'Toutes les destinations eSIM',
    'ar': 'جميع وجهات eSIM',
  });

  String get searchTravel => _t(const {
    'en': 'Where are we traveling?',
    'ru': 'Куда путешествуем?',
    'tj': 'Ба куҷо сафар мекунем?',
    'es': '¿A dónde viajamos?',
    'de': 'Wohin reisen wir?',
    'fr': 'Où partons-nous ?',
    'ar': 'إلى أين نسافر؟',
  });

  String get referralCode => _t(const {
    'en': 'Referral code',
    'ru': 'Реферальный код',
    'tj': 'Рамзи даъват',
    'es': 'Código de referido',
    'de': 'Empfehlungscode',
    'fr': 'Code de parrainage',
    'ar': 'رمز الإحالة',
  });

  String get referralCodeOptional => _t(const {
    'en': 'Referral code (optional)',
    'ru': 'Реф. код (необязательно)',
    'tj': 'Рамзи даъват (ихтиёрӣ)',
    'es': 'Código de referido (opcional)',
    'de': 'Empfehlungscode (optional)',
    'fr': 'Code de parrainage (facultatif)',
    'ar': 'رمز الإحالة (اختياري)',
  });

  String get login => _t(const {
    'en': 'Log in',
    'ru': 'Войти',
    'tj': 'Даромадан',
    'es': 'Iniciar sesión',
    'de': 'Anmelden',
    'fr': 'Se connecter',
    'ar': 'تسجيل الدخول',
  });

  String get signup => _t(const {
    'en': 'Sign up',
    'ru': 'Регистрация',
    'tj': 'Бақайдгирӣ',
    'es': 'Registrarse',
    'de': 'Registrieren',
    'fr': 'S’inscrire',
    'ar': 'إنشاء حساب',
  });

  String get alreadyHaveAccount => _t(const {
    'en': 'Already have an account? Log in',
    'ru': 'Уже есть аккаунт? Войти',
    'tj': 'Аллакай ҳисоб доред? Дароед',
    'es': '¿Ya tienes cuenta? Inicia sesión',
    'de': 'Schon ein Konto? Anmelden',
    'fr': 'Déjà un compte ? Connectez-vous',
    'ar': 'لديك حساب بالفعل؟ سجّل الدخول',
  });

  String get noAccount => _t(const {
    'en': 'New here? Create an account',
    'ru': 'Нет аккаунта? Создать',
    'tj': 'Ҳисоб надоред? Эҷод кунед',
    'es': '¿Eres nuevo? Crea una cuenta',
    'de': 'Neu hier? Konto erstellen',
    'fr': 'Nouveau ici ? Créez un compte',
    'ar': 'جديد هنا؟ أنشئ حسابًا',
  });

  String get earnOneDollar => _t(const {
    'en': 'Earn \$1 for every friend who joins',
    'ru': 'Получайте \$1 за каждого друга',
    'tj': 'Барои ҳар дӯсти ҳамроҳшуда \$1 гиред',
    'es': 'Gana \$1 por cada amigo que se una',
    'de': 'Verdiene \$1 für jeden Freund, der mitmacht',
    'fr': 'Gagnez \$1 pour chaque ami inscrit',
    'ar': 'اربح \u2066\$1\u2069 عن كل صديق ينضم',
  });

  String get yourReferralCode => _t(const {
    'en': 'Your referral code',
    'ru': 'Ваш реферальный код',
    'tj': 'Рамзи даъвати шумо',
    'es': 'Tu código de referido',
    'de': 'Dein Empfehlungscode',
    'fr': 'Votre code de parrainage',
    'ar': 'رمز الإحالة الخاص بك',
  });

  String get referralExplain => _t(const {
    'en':
        'Share your code. When a friend signs up, you get \$1 credit to buy or top up an eSIM.',
    'ru':
        'Поделитесь кодом. Когда друг зарегистрируется, вы получите \$1 на покупку или пополнение eSIM.',
    'tj':
        'Рамзи худро мубодила кунед. Вақте ки дӯстатон ба қайд гирифта мешавад, шумо барои харид ё пур кардани eSIM \$1 мегиред.',
    'es':
        'Comparte tu código. Cuando un amigo se registre, recibirás \$1 de crédito para comprar o recargar una eSIM.',
    'de':
        'Teile deinen Code. Wenn sich ein Freund registriert, bekommst du \$1 Guthaben für den Kauf oder das Aufladen einer eSIM.',
    'fr':
        'Partagez votre code. Quand un ami s’inscrit, vous recevez \$1 de crédit pour acheter ou recharger une eSIM.',
    'ar':
        'شارك رمزك. عندما يسجّل صديقك، تحصل على رصيد \u2066\$1\u2069 لشراء شريحة eSIM أو إعادة شحنها.',
  });

  String get placeOrderNow => _t(const {
    'en': 'Place order now',
    'ru': 'Оформить заказ сейчас',
    'tj': 'Ҳозир фармоиш диҳед',
    'es': 'Hacer pedido ahora',
    'de': 'Jetzt bestellen',
    'fr': 'Commander maintenant',
    'ar': 'اطلب الآن',
  });

  String youSave(String amount, String plan) => _t({
    'en': 'You save $amount with the $plan plan',
    'ru': 'Вы экономите $amount с тарифом на $plan',
    'tj': 'Бо нақшаи $plan шумо $amount сарфа мекунед',
    'es': 'Ahorras $amount con el plan de $plan',
    'de': 'Du sparst $amount mit dem Tarif $plan',
    'fr': 'Vous économisez $amount avec le forfait $plan',
    'ar': 'توفّر $amount مع باقة $plan',
  });

  String get popular => _t(const {
    'en': 'Popular',
    'ru': 'Популярно',
    'tj': 'Маъмул',
    'es': 'Popular',
    'de': 'Beliebt',
    'fr': 'Populaire',
    'ar': 'شائع',
  });

  String get bestValue => _t(const {
    'en': 'Best value',
    'ru': 'Выгодно',
    'tj': 'Беҳтарин нарх',
    'es': 'Mejor precio',
    'de': 'Bester Preis',
    'fr': 'Meilleur prix',
    'ar': 'أفضل قيمة',
  });

  String get topUp => _t(const {
    'en': 'Top-up',
    'ru': 'Пополнить',
    'tj': 'Пур кардан',
    'es': 'Recargar',
    'de': 'Aufladen',
    'fr': 'Recharger',
    'ar': 'إعادة الشحن',
  });

  String get showQr => _t(const {
    'en': 'Show QR',
    'ru': 'Показать QR',
    'tj': 'Намоиши QR',
    'es': 'Mostrar QR',
    'de': 'QR anzeigen',
    'fr': 'Afficher le QR',
    'ar': 'عرض QR',
  });

  String get tariff => _t(const {
    'en': 'Tariff',
    'ru': 'Тариф',
    'tj': 'Тариф',
    'es': 'Tarifa',
    'de': 'Tarif',
    'fr': 'Forfait',
    'ar': 'الباقة',
  });

  String get daysRemaining => _t(const {
    'en': 'Days remaining',
    'ru': 'Осталось дней',
    'tj': 'Рӯзҳои боқимонда',
    'es': 'Días restantes',
    'de': 'Verbleibende Tage',
    'fr': 'Jours restants',
    'ar': 'الأيام المتبقية',
  });

  String get activatedOn => _t(const {
    'en': 'Activated',
    'ru': 'Активирован',
    'tj': 'Фаъол шуд',
    'es': 'Activada',
    'de': 'Aktiviert',
    'fr': 'Activée',
    'ar': 'تاريخ التفعيل',
  });

  String get available => _t(const {
    'en': 'Available',
    'ru': 'Доступно',
    'tj': 'Дастрас',
    'es': 'Disponible',
    'de': 'Verfügbar',
    'fr': 'Disponible',
    'ar': 'متاح',
  });

  String get networkType => _t(const {
    'en': 'Network type',
    'ru': 'Тип сети',
    'tj': 'Навъи шабака',
    'es': 'Tipo de red',
    'de': 'Netztyp',
    'fr': 'Type de réseau',
    'ar': 'نوع الشبكة',
  });

  String get upTo5g => _t(const {
    'en': 'Up to 5G',
    'ru': 'До 5G',
    'tj': 'То 5G',
    'es': 'Hasta 5G',
    'de': 'Bis zu 5G',
    'fr': 'Jusqu’à 5G',
    'ar': 'حتى 5G',
  });

  String get planType => _t(const {
    'en': 'Plan type',
    'ru': 'Тип плана',
    'tj': 'Навъи нақша',
    'es': 'Tipo de plan',
    'de': 'Tarifart',
    'fr': 'Type de forfait',
    'ar': 'نوع الباقة',
  });

  String get dataOnly => _t(const {
    'en': 'Data',
    'ru': 'Данные',
    'tj': 'Интернет',
    'es': 'Datos',
    'de': 'Daten',
    'fr': 'Données',
    'ar': 'بيانات',
  });

  String get copyCode => _t(const {
    'en': 'Copy code',
    'ru': 'Скопировать код',
    'tj': 'Нусхабардории рамз',
    'es': 'Copiar código',
    'de': 'Code kopieren',
    'fr': 'Copier le code',
    'ar': 'نسخ الرمز',
  });

  String get codeCopied => _t(const {
    'en': 'Referral code copied',
    'ru': 'Код скопирован',
    'tj': 'Рамзи даъват нусхабардорӣ шуд',
    'es': 'Código de referido copiado',
    'de': 'Empfehlungscode kopiert',
    'fr': 'Code de parrainage copié',
    'ar': 'تم نسخ رمز الإحالة',
  });

  String get successfulReferrals => _t(const {
    'en': 'Successful referrals',
    'ru': 'Успешные приглашения',
    'tj': 'Даъватҳои муваффақ',
    'es': 'Invitaciones exitosas',
    'de': 'Erfolgreiche Empfehlungen',
    'fr': 'Parrainages réussis',
    'ar': 'الإحالات الناجحة',
  });

  String get useCredit => _t(const {
    'en': 'Use eSIMore credit',
    'ru': 'Использовать кредит eSIMore',
    'tj': 'Истифодаи кредити eSIMore',
    'es': 'Usar crédito eSIMore',
    'de': 'eSIMore-Guthaben nutzen',
    'fr': 'Utiliser le crédit eSIMore',
    'ar': 'استخدام رصيد eSIMore',
  });

  String get creditApplied => _t(const {
    'en': 'Credit applied to this order',
    'ru': 'Кредит применён к заказу',
    'tj': 'Кредит ба ин фармоиш истифода шуд',
    'es': 'Crédito aplicado a este pedido',
    'de': 'Guthaben auf diese Bestellung angewendet',
    'fr': 'Crédit appliqué à cette commande',
    'ar': 'تم تطبيق الرصيد على هذا الطلب',
  });

  String get fullName => _t(const {
    'en': 'Full name',
    'ru': 'Имя',
    'tj': 'Ному насаб',
    'es': 'Nombre completo',
    'de': 'Vollständiger Name',
    'fr': 'Nom complet',
    'ar': 'الاسم الكامل',
  });

  String get password => _t(const {
    'en': 'Password',
    'ru': 'Пароль',
    'tj': 'Парол',
    'es': 'Contraseña',
    'de': 'Passwort',
    'fr': 'Mot de passe',
    'ar': 'كلمة المرور',
  });

  String get emailLabel => _t(const {
    'en': 'Email',
    'ru': 'Эл. почта',
    'tj': 'Почтаи электронӣ',
    'es': 'Correo electrónico',
    'de': 'E-Mail',
    'fr': 'E-mail',
    'ar': 'البريد الإلكتروني',
  });

  String get welcomeBack => _t(const {
    'en': 'Welcome back',
    'ru': 'С возвращением',
    'tj': 'Хуш омадед',
    'es': 'Bienvenido de nuevo',
    'de': 'Willkommen zurück',
    'fr': 'Bon retour',
    'ar': 'مرحبًا بعودتك',
  });

  String get createAccount => _t(const {
    'en': 'Create your account',
    'ru': 'Создайте аккаунт',
    'tj': 'Ҳисоби худро эҷод кунед',
    'es': 'Crea tu cuenta',
    'de': 'Erstelle dein Konto',
    'fr': 'Créez votre compte',
    'ar': 'أنشئ حسابك',
  });



  String get welcomeToApp => _t(const {
    'en': 'Welcome to ZoodTime',
    'ru': 'Добро пожаловать в ZoodTime',
    'tj': 'Ба ZoodTime хуш омадед',
    'es': 'Bienvenido a ZoodTime',
    'de': 'Willkommen bei ZoodTime',
    'fr': 'Bienvenue sur ZoodTime',
    'ar': 'مرحبًا بك في ZoodTime',
  });

  String get continueWithGoogle => _t(const {
    'en': 'Continue with Google',
    'ru': 'Продолжить с Google',
    'tj': 'Идома бо Google',
    'es': 'Continuar con Google',
    'de': 'Weiter mit Google',
    'fr': 'Continuer avec Google',
    'ar': 'المتابعة باستخدام Google',
  });

  String get continueWithApple => _t(const {
    'en': 'Continue with Apple',
    'ru': 'Продолжить с Apple',
    'tj': 'Идома бо Apple',
    'es': 'Continuar con Apple',
    'de': 'Weiter mit Apple',
    'fr': 'Continuer avec Apple',
    'ar': 'المتابعة باستخدام Apple',
  });

  String get continueWithFacebook => _t(const {
    'en': 'Continue with Facebook',
    'ru': 'Продолжить с Facebook',
    'tj': 'Идома бо Facebook',
    'es': 'Continuar con Facebook',
    'de': 'Weiter mit Facebook',
    'fr': 'Continuer avec Facebook',
    'ar': 'المتابعة باستخدام Facebook',
  });

  String get continueWithEmail => _t(const {
    'en': 'Continue with email',
    'ru': 'Продолжить с эл. почтой',
    'tj': 'Идома бо почтаи электронӣ',
    'es': 'Continuar con el correo',
    'de': 'Weiter mit E-Mail',
    'fr': 'Continuer avec l’e-mail',
    'ar': 'المتابعة بالبريد الإلكتروني',
  });

  String get enterVerificationCode => _t(const {
    'en': 'Enter verification code',
    'ru': 'Введите код подтверждения',
    'tj': 'Рамзи тасдиқро ворид кунед',
    'es': 'Introduce el código de verificación',
    'de': 'Bestätigungscode eingeben',
    'fr': 'Saisissez le code de vérification',
    'ar': 'أدخل رمز التحقق',
  });

  String otpSentTo(String email) => _t({
    'en': 'We sent a 6-digit code to $email',
    'ru': 'Мы отправили 6-значный код на $email',
    'tj': 'Мо рамзи 6-рақамаро ба $email фиристодем',
    'es': 'Enviamos un código de 6 dígitos a $email',
    'de': 'Wir haben einen 6-stelligen Code an $email gesendet',
    'fr': 'Nous avons envoyé un code à 6 chiffres à $email',
    'ar': 'أرسلنا رمزًا من 6 أرقام إلى $email',
  });

  String get resendCode => _t(const {
    'en': 'Resend code',
    'ru': 'Отправить код снова',
    'tj': 'Рамзро дубора фиристед',
    'es': 'Reenviar código',
    'de': 'Code erneut senden',
    'fr': 'Renvoyer le code',
    'ar': 'إعادة إرسال الرمز',
  });

  String resendCodeIn(int seconds) => _t({
    'en': 'Resend code in ${seconds}s',
    'ru': 'Отправить код снова через $seconds с',
    'tj': 'Фиристодани дубора пас аз $seconds с',
    'es': 'Reenviar código en $seconds s',
    'de': 'Code erneut senden in $seconds s',
    'fr': 'Renvoyer le code dans $seconds s',
    'ar': 'إعادة إرسال الرمز خلال $seconds ث',
  });

  String get otpResent => _t(const {
    'en': 'A new code was sent to your email',
    'ru': 'Новый код отправлен на вашу эл. почту',
    'tj': 'Рамзи нав ба почтаи шумо фиристода шуд',
    'es': 'Enviamos un nuevo código a tu correo',
    'de': 'Ein neuer Code wurde an deine E-Mail gesendet',
    'fr': 'Un nouveau code a été envoyé à votre e-mail',
    'ar': 'تم إرسال رمز جديد إلى بريدك الإلكتروني',
  });

  String get lastUsed => _t(const {
    'en': 'Last Used',
    'ru': 'Недавно',
    'tj': 'Охирин',
    'es': 'Último uso',
    'de': 'Zuletzt',
    'fr': 'Récent',
    'ar': 'آخر استخدام',
  });

  String get orDivider => _t(const {
    'en': 'OR',
    'ru': 'ИЛИ',
    'tj': 'Ё',
    'es': 'O',
    'de': 'ODER',
    'fr': 'OU',
    'ar': 'أو',
  });

  String get authTerms => _t(const {
    'en':
        'By continuing, you agree to our Terms & Conditions and Privacy Policy.',
    'ru':
        'Продолжая, вы соглашаетесь с Условиями использования и Политикой конфиденциальности.',
    'tj':
        'Бо идома додан, шумо бо Шартҳои истифода ва Сиёсати махфияти мо розӣ мешавед.',
    'es':
        'Al continuar, aceptas nuestros Términos y condiciones y la Política de privacidad.',
    'de':
        'Wenn du fortfährst, stimmst du unseren AGB und der Datenschutzrichtlinie zu.',
    'fr':
        'En continuant, vous acceptez nos Conditions générales et notre Politique de confidentialité.',
    'ar': 'بالمتابعة، فإنك توافق على الشروط والأحكام وسياسة الخصوصية.',
  });

  /// Exact part of [authTerms] that opens the terms.
  String get authTermsLink => _t(const {
    'en': 'Terms & Conditions',
    'ru': 'Условиями использования',
    'tj': 'Шартҳои истифода',
    'es': 'Términos y condiciones',
    'de': 'AGB',
    'fr': 'Conditions générales',
    'ar': 'الشروط والأحكام',
  });

  /// Exact part of [authTerms] that opens the privacy policy.
  String get authPrivacyLink => _t(const {
    'en': 'Privacy Policy',
    'ru': 'Политикой конфиденциальности',
    'tj': 'Сиёсати махфияти',
    'es': 'Política de privacidad',
    'de': 'Datenschutzrichtlinie',
    'fr': 'Politique de confidentialité',
    'ar': 'سياسة الخصوصية',
  });

  String get saveChanges => _t(const {
    'en': 'Save',
    'ru': 'Сохранить',
    'tj': 'Нигоҳ доштан',
    'es': 'Guardar',
    'de': 'Speichern',
    'fr': 'Enregistrer',
    'ar': 'حفظ',
  });

  String get profileUpdated => _t(const {
    'en': 'Profile updated',
    'ru': 'Профиль обновлён',
    'tj': 'Профил нав карда шуд',
    'es': 'Perfil actualizado',
    'de': 'Profil aktualisiert',
    'fr': 'Profil mis à jour',
    'ar': 'تم تحديث الملف الشخصي',
  });

  String get editProfile => _t(const {
    'en': 'Edit profile',
    'ru': 'Редактировать профиль',
    'tj': 'Таҳрири профил',
    'es': 'Editar perfil',
    'de': 'Profil bearbeiten',
    'fr': 'Modifier le profil',
    'ar': 'تعديل الملف الشخصي',
  });

  String get buy => _t(const {
    'en': 'Buy',
    'ru': 'Купить',
    'tj': 'Харидан',
    'es': 'Comprar',
    'de': 'Kaufen',
    'fr': 'Acheter',
    'ar': 'شراء',
  });

  String get activeTab => _t(const {
    'en': 'Active',
    'ru': 'Активные',
    'tj': 'Фаъол',
    'es': 'Activas',
    'de': 'Aktiv',
    'fr': 'Actives',
    'ar': 'النشطة',
  });

  String get completedTab => _t(const {
    'en': 'Completed',
    'ru': 'Завершённые',
    'tj': 'Анҷомёфта',
    'es': 'Finalizadas',
    'de': 'Abgeschlossen',
    'fr': 'Terminées',
    'ar': 'المكتملة',
  });

  String get noActiveEsims => _t(const {
    'en': 'No active eSIMs',
    'ru': 'Нет активных eSIM',
    'tj': 'eSIM-и фаъол нест',
    'es': 'No hay eSIM activas',
    'de': 'Keine aktiven eSIMs',
    'fr': 'Aucune eSIM active',
    'ar': 'لا توجد شرائح eSIM نشطة',
  });

  String get noCompletedEsims => _t(const {
    'en': 'No completed eSIMs',
    'ru': 'Нет завершённых eSIM',
    'tj': 'eSIM-и анҷомёфта нест',
    'es': 'No hay eSIM finalizadas',
    'de': 'Keine abgeschlossenen eSIMs',
    'fr': 'Aucune eSIM terminée',
    'ar': 'لا توجد شرائح eSIM مكتملة',
  });

  String get packageDetails => _t(const {
    'en': 'Plan details',
    'ru': 'Детали тарифа',
    'tj': 'Тафсилоти нақша',
    'es': 'Detalles del plan',
    'de': 'Tarifdetails',
    'fr': 'Détails du forfait',
    'ar': 'تفاصيل الباقة',
  });

  String get bonusBalance => _t(const {
    'en': 'My bonus balance',
    'ru': 'Мой бонусный баланс',
    'tj': 'Баланси бонуси ман',
    'es': 'Mi saldo de bonos',
    'de': 'Mein Bonusguthaben',
    'fr': 'Mon solde bonus',
    'ar': 'رصيد المكافآت',
  });

  String get shareCode => _t(const {
    'en': 'Share code',
    'ru': 'Поделиться кодом',
    'tj': 'Мубодилаи рамз',
    'es': 'Compartir código',
    'de': 'Code teilen',
    'fr': 'Partager le code',
    'ar': 'مشاركة الرمز',
  });

  String get emailVerified => _t(const {
    'en': 'Email address verified',
    'ru': 'Адрес электронной почты подтверждён',
    'tj': 'Почтаи электронӣ тасдиқ шуд',
    'es': 'Correo electrónico verificado',
    'de': 'E-Mail-Adresse bestätigt',
    'fr': 'Adresse e-mail vérifiée',
    'ar': 'تم التحقق من البريد الإلكتروني',
  });

  String get account => _t(const {
    'en': 'Account',
    'ru': 'Учётная запись',
    'tj': 'Ҳисоб',
    'es': 'Cuenta',
    'de': 'Konto',
    'fr': 'Compte',
    'ar': 'الحساب',
  });

  String get savedCards => _t(const {
    'en': 'Saved cards',
    'ru': 'Сохранённые карты',
    'tj': 'Кортҳои захирашуда',
    'es': 'Tarjetas guardadas',
    'de': 'Gespeicherte Karten',
    'fr': 'Cartes enregistrées',
    'ar': 'البطاقات المحفوظة',
  });

  String get notificationSettings => _t(const {
    'en': 'Notification settings',
    'ru': 'Настройки уведомлений',
    'tj': 'Танзимоти огоҳиҳо',
    'es': 'Ajustes de notificaciones',
    'de': 'Benachrichtigungseinstellungen',
    'fr': 'Paramètres de notification',
    'ar': 'إعدادات الإشعارات',
  });

  String get helpCenter => _t(const {
    'en': 'Help center',
    'ru': 'Справочный центр',
    'tj': 'Маркази кӯмак',
    'es': 'Centro de ayuda',
    'de': 'Hilfecenter',
    'fr': 'Centre d’aide',
    'ar': 'مركز المساعدة',
  });

  String get faq => _t(const {
    'en': 'Frequently asked questions',
    'ru': 'Часто задаваемые вопросы',
    'tj': 'Саволҳои маъмул',
    'es': 'Preguntas frecuentes',
    'de': 'Häufig gestellte Fragen',
    'fr': 'Questions fréquentes',
    'ar': 'الأسئلة الشائعة',
  });

  String get additionalInfo => _t(const {
    'en': 'Additional information',
    'ru': 'Дополнительная информация',
    'tj': 'Маълумоти иловагӣ',
    'es': 'Información adicional',
    'de': 'Weitere Informationen',
    'fr': 'Informations complémentaires',
    'ar': 'معلومات إضافية',
  });

  String get accountInformation => _t(const {
    'en': 'Account Information',
    'ru': 'Информация аккаунта',
    'tj': 'Маълумоти ҳисоб',
    'es': 'Información de la cuenta',
    'de': 'Kontoinformationen',
    'fr': 'Informations du compte',
    'ar': 'معلومات الحساب',
  });

  String get updateInformation => _t(const {
    'en': 'Update Information',
    'ru': 'Обновить данные',
    'tj': 'Навсозии маълумот',
    'es': 'Actualizar información',
    'de': 'Daten aktualisieren',
    'fr': 'Mettre à jour',
    'ar': 'تحديث المعلومات',
  });

  String get changePassword => _t(const {
    'en': 'Change password',
    'ru': 'Сменить пароль',
    'tj': 'Иваз кардани парол',
    'es': 'Cambiar contraseña',
    'de': 'Passwort ändern',
    'fr': 'Changer le mot de passe',
    'ar': 'تغيير كلمة المرور',
  });

  String get currentPassword => _t(const {
    'en': 'Current password',
    'ru': 'Текущий пароль',
    'tj': 'Пароли ҷорӣ',
    'es': 'Contraseña actual',
    'de': 'Aktuelles Passwort',
    'fr': 'Mot de passe actuel',
    'ar': 'كلمة المرور الحالية',
  });

  String get newPassword => _t(const {
    'en': 'New password',
    'ru': 'Новый пароль',
    'tj': 'Пароли нав',
    'es': 'Nueva contraseña',
    'de': 'Neues Passwort',
    'fr': 'Nouveau mot de passe',
    'ar': 'كلمة المرور الجديدة',
  });

  String get deleteAccount => _t(const {
    'en': 'Delete Account',
    'ru': 'Удалить аккаунт',
    'tj': 'Нест кардани ҳисоб',
    'es': 'Eliminar cuenta',
    'de': 'Konto löschen',
    'fr': 'Supprimer le compte',
    'ar': 'حذف الحساب',
  });

  String get deleteAccountHint => _t(const {
    'en':
        'Delete your account permanently and all associated information from eSIMo servers.',
    'ru': 'Удалить аккаунт и все связанные данные с серверов eSIMo навсегда.',
    'tj':
        'Ҳисоби худ ва ҳамаи маълумоти марбутро аз серверҳои eSIMo ба таври доимӣ нест кунед.',
    'es':
        'Elimina de forma permanente tu cuenta y toda la información asociada de los servidores de eSIMo.',
    'de':
        'Lösche dein Konto und alle zugehörigen Daten dauerhaft von den eSIMo-Servern.',
    'fr':
        'Supprimez définitivement votre compte et toutes les données associées des serveurs eSIMo.',
    'ar': 'احذف حسابك وجميع المعلومات المرتبطة به نهائيًا من خوادم eSIMo.',
  });

  String get deleteAccountConfirm => _t(const {
    'en': 'This cannot be undone. Delete your account?',
    'ru': 'Это нельзя отменить. Удалить аккаунт?',
    'tj': 'Ин амалро бозгардондан мумкин нест. Ҳисоби шумо нест карда шавад?',
    'es': 'Esta acción no se puede deshacer. ¿Eliminar tu cuenta?',
    'de': 'Das kann nicht rückgängig gemacht werden. Konto löschen?',
    'fr': 'Cette action est irréversible. Supprimer votre compte ?',
    'ar': 'لا يمكن التراجع عن هذا الإجراء. هل تريد حذف حسابك؟',
  });

  String get passwordChanged => _t(const {
    'en': 'Password updated',
    'ru': 'Пароль обновлён',
    'tj': 'Парол иваз шуд',
    'es': 'Contraseña actualizada',
    'de': 'Passwort aktualisiert',
    'fr': 'Mot de passe mis à jour',
    'ar': 'تم تحديث كلمة المرور',
  });

  String get balance => _t(const {
    'en': 'Balance',
    'ru': 'Баланс',
    'tj': 'Баланс',
    'es': 'Saldo',
    'de': 'Guthaben',
    'fr': 'Solde',
    'ar': 'الرصيد',
  });

  String get addMoney => _t(const {
    'en': 'Add money',
    'ru': 'Пополнить баланс',
    'tj': 'Пур кардани баланс',
    'es': 'Añadir saldo',
    'de': 'Guthaben aufladen',
    'fr': 'Ajouter de l’argent',
    'ar': 'إضافة رصيد',
  });

  String get useBalance => _t(const {
    'en': 'Use balance',
    'ru': 'Использовать баланс',
    'tj': 'Истифодаи баланс',
    'es': 'Usar saldo',
    'de': 'Guthaben nutzen',
    'fr': 'Utiliser le solde',
    'ar': 'استخدام الرصيد',
  });

  String get forPurchases => _t(const {
    'en': 'For purchases',
    'ru': 'Для покупок',
    'tj': 'Барои харид',
    'es': 'Para compras',
    'de': 'Für Einkäufe',
    'fr': 'Pour vos achats',
    'ar': 'للمشتريات',
  });

  String get goToStore => _t(const {
    'en': 'Go to store',
    'ru': 'В магазин',
    'tj': 'Ба мағоза',
    'es': 'Ir a la tienda',
    'de': 'Zum Shop',
    'fr': 'Aller à la boutique',
    'ar': 'الذهاب إلى المتجر',
  });

  String get getBalance => _t(const {
    'en': 'Get balance',
    'ru': 'Получить баланс',
    'tj': 'Гирифтани баланс',
    'es': 'Obtener saldo',
    'de': 'Guthaben erhalten',
    'fr': 'Obtenir du solde',
    'ar': 'الحصول على رصيد',
  });

  String get inviteFriends => _t(const {
    'en': 'Invite friends',
    'ru': 'Пригласить друзей',
    'tj': 'Даъвати дӯстон',
    'es': 'Invitar amigos',
    'de': 'Freunde einladen',
    'fr': 'Inviter des amis',
    'ar': 'دعوة الأصدقاء',
  });

  String get inviteNow => _t(const {
    'en': 'Invite now',
    'ru': 'Пригласить',
    'tj': 'Даъват кардан',
    'es': 'Invitar ahora',
    'de': 'Jetzt einladen',
    'fr': 'Inviter',
    'ar': 'ادعُ الآن',
  });

  String get transactionHistory => _t(const {
    'en': 'Transaction history',
    'ru': 'История операций',
    'tj': 'Таърихи амалиётҳо',
    'es': 'Historial de transacciones',
    'de': 'Transaktionsverlauf',
    'fr': 'Historique des transactions',
    'ar': 'سجل المعاملات',
  });

  String get noTransactions => _t(const {
    'en': 'No transactions yet',
    'ru': 'Операций пока нет',
    'tj': 'Ҳоло амалиёт нест',
    'es': 'Aún no hay transacciones',
    'de': 'Noch keine Transaktionen',
    'fr': 'Aucune transaction pour le moment',
    'ar': 'لا توجد معاملات بعد',
  });

  String get amount => _t(const {
    'en': 'Amount',
    'ru': 'Сумма',
    'tj': 'Маблағ',
    'es': 'Importe',
    'de': 'Betrag',
    'fr': 'Montant',
    'ar': 'المبلغ',
  });

  String get paymentFailed => _t(const {
    'en': 'Payment failed. Please try again.',
    'ru': 'Оплата не прошла. Попробуйте ещё раз.',
    'tj': 'Пардохт нашуд. Бори дигар кӯшиш кунед.',
    'es': 'El pago falló. Inténtalo de nuevo.',
    'de': 'Zahlung fehlgeschlagen. Bitte versuche es erneut.',
    'fr': 'Le paiement a échoué. Veuillez réessayer.',
    'ar': 'فشلت عملية الدفع. يرجى المحاولة مرة أخرى.',
  });

  String get continueToPayment => _t(const {
    'en': 'Continue to payment',
    'ru': 'Перейти к оплате',
    'tj': 'Гузаштан ба пардохт',
    'es': 'Continuar al pago',
    'de': 'Weiter zur Zahlung',
    'fr': 'Continuer vers le paiement',
    'ar': 'المتابعة إلى الدفع',
  });

  String get preparingPayment => _t(const {
    'en': 'Preparing your payment…',
    'ru': 'Подготавливаем оплату…',
    'tj': 'Пардохт омода мешавад…',
    'es': 'Preparando tu pago…',
    'de': 'Zahlung wird vorbereitet…',
    'fr': 'Préparation de votre paiement…',
    'ar': 'جارٍ تجهيز الدفع…',
  });

  String get waitingForPayment => _t(const {
    'en':
        'Choose a payment method and pay on the Paysera page. Your balance is updated after the payment is confirmed.',
    'ru':
        'Выберите способ оплаты и оплатите на странице Paysera. Баланс обновится после подтверждения оплаты.',
    'tj':
        'Тарзи пардохтро интихоб кунед ва дар саҳифаи Paysera пардохт намоед. Баланс пас аз тасдиқи пардохт нав мешавад.',
    'es':
        'Elige un método de pago y paga en la página de Paysera. Tu saldo se actualizará cuando se confirme el pago.',
    'de':
        'Wähle eine Zahlungsmethode und bezahle auf der Paysera-Seite. Dein Guthaben wird nach Bestätigung der Zahlung aktualisiert.',
    'fr':
        'Choisissez un moyen de paiement et payez sur la page Paysera. Votre solde sera mis à jour une fois le paiement confirmé.',
    'ar':
        'اختر طريقة الدفع وادفع على صفحة Paysera. سيتم تحديث رصيدك بعد تأكيد الدفع.',
  });

  String get openPaymentPage => _t(const {
    'en': 'Open payment page',
    'ru': 'Открыть страницу оплаты',
    'tj': 'Кушодани саҳифаи пардохт',
    'es': 'Abrir página de pago',
    'de': 'Zahlungsseite öffnen',
    'fr': 'Ouvrir la page de paiement',
    'ar': 'فتح صفحة الدفع',
  });

  String get paymentPageNotOpened => _t(const {
    'en': 'Could not open the payment page.',
    'ru': 'Не удалось открыть страницу оплаты.',
    'tj': 'Саҳифаи пардохт кушода нашуд.',
    'es': 'No se pudo abrir la página de pago.',
    'de': 'Die Zahlungsseite konnte nicht geöffnet werden.',
    'fr': 'Impossible d’ouvrir la page de paiement.',
    'ar': 'تعذّر فتح صفحة الدفع.',
  });

  String get paymentCancelled => _t(const {
    'en': 'The payment was cancelled. Nothing was added to your balance.',
    'ru': 'Оплата отменена. Баланс не изменился.',
    'tj': 'Пардохт бекор шуд. Ба баланси шумо чизе илова нашуд.',
    'es': 'El pago se canceló. No se añadió nada a tu saldo.',
    'de':
        'Die Zahlung wurde abgebrochen. Deinem Guthaben wurde nichts hinzugefügt.',
    'fr': 'Le paiement a été annulé. Rien n’a été ajouté à votre solde.',
    'ar': 'تم إلغاء الدفع. لم تتم إضافة أي مبلغ إلى رصيدك.',
  });

  String get signInToAddMoney => _t(const {
    'en': 'Sign in to add money.',
    'ru': 'Войдите, чтобы пополнить баланс.',
    'tj': 'Барои пур кардани баланс ворид шавед.',
    'es': 'Inicia sesión para añadir saldo.',
    'de': 'Melde dich an, um Guthaben aufzuladen.',
    'fr': 'Connectez-vous pour ajouter de l’argent.',
    'ar': 'سجّل الدخول لإضافة رصيد.',
  });

  String get done => _t(const {
    'en': 'Done',
    'ru': 'Готово',
    'tj': 'Тайёр',
    'es': 'Listo',
    'de': 'Fertig',
    'fr': 'Terminé',
    'ar': 'تم',
  });

  String get tryAgain => _t(const {
    'en': 'Try again',
    'ru': 'Попробовать снова',
    'tj': 'Бори дигар кӯшиш кунед',
    'es': 'Reintentar',
    'de': 'Erneut versuchen',
    'fr': 'Réessayer',
    'ar': 'حاول مرة أخرى',
  });

  String get deviceSupportsEsim => _t(const {
    'en': 'Your device supports eSIM',
    'ru': 'Ваше устройство поддерживает eSIM',
    'tj': 'Дастгоҳи шумо eSIM-ро дастгирӣ мекунад',
    'es': 'Tu dispositivo es compatible con eSIM',
    'de': 'Dein Gerät unterstützt eSIM',
    'fr': 'Votre appareil prend en charge l’eSIM',
    'ar': 'جهازك يدعم eSIM',
  });

  String get deviceMayNotSupportEsim => _t(const {
    'en': 'Your device may not support eSIM. Please check before buying',
    'ru':
        'Ваше устройство может не поддерживать eSIM. Проверьте перед покупкой',
    'tj': 'Дастгоҳи шумо шояд eSIM-ро дастгирӣ накунад. Пеш аз харид санҷед',
    'es':
        'Es posible que tu dispositivo no sea compatible con eSIM. Compruébalo antes de comprar',
    'de':
        'Dein Gerät unterstützt eSIM möglicherweise nicht. Bitte prüfe das vor dem Kauf',
    'fr':
        'Votre appareil ne prend peut-être pas en charge l’eSIM. Vérifiez avant d’acheter',
    'ar': 'قد لا يدعم جهازك eSIM. يرجى التحقق قبل الشراء',
  });

  String get deviceMayNotSupportEsimShort => _t(const {
    'en': 'Your device may not support eSIM',
    'ru': 'Возможно, нет поддержки eSIM',
    'tj': 'Шояд eSIM дастгирӣ нашавад',
    'es': 'Tu dispositivo podría no admitir eSIM',
    'de': 'Gerät evtl. nicht eSIM-fähig',
    'fr': 'Votre appareil peut ne pas gérer l’eSIM',
    'ar': 'قد لا يدعم جهازك eSIM',
  });

  String get checkEsimSupport => _t(const {
    'en': 'Check eSIM support',
    'ru': 'Проверить поддержку eSIM',
    'tj': 'Санҷиши дастгирии eSIM',
    'es': 'Comprobar compatibilidad con eSIM',
    'de': 'eSIM-Unterstützung prüfen',
    'fr': 'Vérifier la compatibilité eSIM',
    'ar': 'التحقق من دعم eSIM',
  });

  String get listOfEsimPhones => _t(const {
    'en': 'List of eSIM phones',
    'ru': 'Список телефонов с eSIM',
    'tj': 'Рӯйхати телефонҳои дорои eSIM',
    'es': 'Lista de teléfonos con eSIM',
    'de': 'Liste der eSIM-Telefone',
    'fr': 'Liste des téléphones eSIM',
    'ar': 'قائمة الهواتف التي تدعم eSIM',
  });

  String get supportedDevices => _t(const {
    'en': 'Supported devices',
    'ru': 'Устройства с eSIM',
    'tj': 'Дастгоҳҳои мувофиқ',
    'es': 'Dispositivos compatibles',
    'de': 'Unterstützte Geräte',
    'fr': 'Appareils compatibles',
    'ar': 'الأجهزة المدعومة',
  });

  String get howToCheckEsim => _t(const {
    'en': 'How to check your phone',
    'ru': 'Как проверить телефон',
    'tj': 'Телефони худро чӣ тавр санҷед',
    'es': 'Cómo comprobar tu teléfono',
    'de': 'So prüfst du dein Telefon',
    'fr': 'Comment vérifier votre téléphone',
    'ar': 'كيفية فحص هاتفك',
  });

  String get checkEsimDial => _t(const {
    'en': 'Dial *#06#. If you see an EID number, your phone has eSIM.',
    'ru': 'Наберите *#06#. Если отображается номер EID, в телефоне есть eSIM.',
    'tj': '*#06#-ро чинед. Агар рақами EID-ро бинед, телефони шумо eSIM дорад.',
    'es': 'Marca *#06#. Si ves un número EID, tu teléfono tiene eSIM.',
    'de':
        'Wähle *#06#. Wenn eine EID-Nummer angezeigt wird, hat dein Telefon eSIM.',
    'fr':
        'Composez *#06#. Si un numéro EID s’affiche, votre téléphone dispose de l’eSIM.',
    'ar': 'اطلب \u2066*#06#\u2069. إذا ظهر رقم EID فهاتفك يدعم eSIM.',
  });

  String get checkEsimIphone => _t(const {
    'en': 'iPhone: open Settings → Cellular and look for “Add eSIM”.',
    'ru':
        'iPhone: откройте «Настройки» → «Сотовая связь» и найдите «Добавить eSIM».',
    'tj':
        'iPhone: «Танзимот» → «Алоқаи мобилӣ»-ро кушоед ва «Иловаи eSIM»-ро ҷӯед.',
    'es': 'iPhone: abre Ajustes → Datos móviles y busca “Añadir eSIM”.',
    'de':
        'iPhone: Öffne Einstellungen → Mobilfunk und suche nach „eSIM hinzufügen“.',
    'fr':
        'iPhone : ouvrez Réglages → Données cellulaires et cherchez « Ajouter une eSIM ».',
    'ar': 'iPhone: افتح الإعدادات ← خلوي وابحث عن «إضافة eSIM».',
  });

  String get checkEsimAndroid => _t(const {
    'en':
        'Android: open Settings → Network & internet → SIMs and look for “Add eSIM”. Menu names vary by brand.',
    'ru':
        'Android: откройте «Настройки» → «Сеть и интернет» → «SIM-карты» и найдите «Добавить eSIM». Названия меню зависят от марки.',
    'tj':
        'Android: «Танзимот» → «Шабака ва интернет» → «SIM-кортҳо»-ро кушоед ва «Иловаи eSIM»-ро ҷӯед. Номи менюҳо вобаста ба тамға фарқ мекунад.',
    'es':
        'Android: abre Ajustes → Redes e Internet → SIM y busca “Añadir eSIM”. Los nombres de los menús varían según la marca.',
    'de':
        'Android: Öffne Einstellungen → Netzwerk und Internet → SIM-Karten und suche nach „eSIM hinzufügen“. Die Menünamen variieren je nach Marke.',
    'fr':
        'Android : ouvrez Paramètres → Réseau et Internet → Cartes SIM et cherchez « Ajouter une eSIM ». Les noms des menus varient selon la marque.',
    'ar':
        'Android: افتح الإعدادات ← الشبكة والإنترنت ← شرائح SIM وابحث عن «إضافة eSIM». تختلف أسماء القوائم حسب العلامة التجارية.',
  });

  String get beforeYouBuy => _t(const {
    'en': 'Before you buy',
    'ru': 'Перед покупкой',
    'tj': 'Пеш аз харид',
    'es': 'Antes de comprar',
    'de': 'Vor dem Kauf',
    'fr': 'Avant d’acheter',
    'ar': 'قبل الشراء',
  });

  String get esimLimitHardware => _t(const {
    'en':
        'The check shows that your phone has eSIM hardware. It does not guarantee that a specific eSIM can be installed.',
    'ru':
        'Проверка показывает, что в телефоне есть модуль eSIM. Она не гарантирует установку конкретного профиля.',
    'tj':
        'Санҷиш нишон медиҳад, ки телефони шумо модули eSIM дорад. Он насби eSIM-и мушаххасро кафолат намедиҳад.',
    'es':
        'La comprobación indica que tu teléfono tiene hardware eSIM. No garantiza que se pueda instalar una eSIM concreta.',
    'de':
        'Die Prüfung zeigt, dass dein Telefon eSIM-Hardware hat. Sie garantiert nicht, dass eine bestimmte eSIM installiert werden kann.',
    'fr':
        'La vérification indique que votre téléphone dispose du matériel eSIM. Elle ne garantit pas qu’une eSIM donnée puisse être installée.',
    'ar':
        'يوضح الفحص أن هاتفك يحتوي على مكوّنات eSIM. ولا يضمن إمكانية تثبيت شريحة eSIM معيّنة.',
  });

  String get esimLimitCarrierLock => _t(const {
    'en':
        'Your phone must be unlocked. We cannot detect a carrier lock, so ask your carrier if you are not sure.',
    'ru':
        'Телефон не должен быть привязан к оператору. Мы не можем определить блокировку, поэтому при сомнениях уточните у своего оператора.',
    'tj':
        'Телефони шумо бояд ба оператор баста набошад. Мо қулфи операторро муайян карда наметавонем, бинобар ин агар мутмаин набошед, аз операторатон пурсед.',
    'es':
        'Tu teléfono debe estar liberado. No podemos detectar el bloqueo de operador; si tienes dudas, consulta a tu operador.',
    'de':
        'Dein Telefon muss entsperrt sein. Wir können einen SIM-Lock nicht erkennen. Frag im Zweifel deinen Anbieter.',
    'fr':
        'Votre téléphone doit être déverrouillé. Nous ne pouvons pas détecter un verrouillage opérateur ; en cas de doute, demandez à votre opérateur.',
    'ar':
        'يجب أن يكون هاتفك غير مقفل على شبكة. لا يمكننا اكتشاف قفل المشغّل، لذا اسأل مشغّلك إذا لم تكن متأكدًا.',
  });

  String get esimLimitChina => _t(const {
    'en':
        'iPhones are checked by model. Many iPhones from mainland China have two physical SIM slots and no eSIM, so the result may be wrong.',
    'ru':
        'iPhone проверяется по модели. Многие iPhone из материкового Китая имеют два слота для физических SIM и не имеют eSIM, поэтому результат может быть неверным.',
    'tj':
        'iPhone аз рӯи модел санҷида мешавад. Бисёр iPhone-ҳои Чини материкӣ ду ҷойи SIM-корти физикӣ доранд ва eSIM надоранд, бинобар ин натиҷа метавонад нодуруст бошад.',
    'es':
        'Los iPhone se comprueban por modelo. Muchos iPhone de China continental tienen dos ranuras para SIM físicas y no tienen eSIM, por lo que el resultado puede ser incorrecto.',
    'de':
        'iPhones werden nach Modell geprüft. Viele iPhones aus Festlandchina haben zwei Steckplätze für physische SIM-Karten und keine eSIM. Das Ergebnis kann daher falsch sein.',
    'fr':
        'Les iPhone sont vérifiés par modèle. De nombreux iPhone de Chine continentale ont deux emplacements SIM physiques et pas d’eSIM ; le résultat peut donc être erroné.',
    'ar':
        'يتم فحص أجهزة iPhone حسب الطراز. كثير من أجهزة iPhone من البر الرئيسي للصين بها منفذان لشريحتي SIM فعليتين ولا تدعم eSIM، لذا قد تكون النتيجة غير صحيحة.',
  });

  String get esimLimitRegion => _t(const {
    'en':
        'This list shows common models. Some versions sold in certain countries do not have eSIM.',
    'ru':
        'В списке указаны распространённые модели. В некоторых странах продаются версии без eSIM.',
    'tj':
        'Дар ин рӯйхат моделҳои маъмул оварда шудаанд. Баъзе версияҳои дар кишварҳои муайян фурӯхташаванда eSIM надоранд.',
    'es':
        'Esta lista muestra modelos habituales. Algunas versiones vendidas en ciertos países no tienen eSIM.',
    'de':
        'Diese Liste zeigt gängige Modelle. Manche in bestimmten Ländern verkaufte Versionen haben keine eSIM.',
    'fr':
        'Cette liste présente les modèles courants. Certaines versions vendues dans certains pays n’ont pas d’eSIM.',
    'ar':
        'تعرض هذه القائمة الطرازات الشائعة. بعض الإصدارات المبيعة في دول معيّنة لا تدعم eSIM.',
  });

  String moneyAdded(String amount) => _t({
    'en': '$amount added to your balance',
    'ru': 'Баланс пополнен на $amount',
    'tj': '$amount ба баланси шумо илова шуд',
    'es': 'Se añadieron $amount a tu saldo',
    'de': '$amount wurden deinem Guthaben hinzugefügt',
    'fr': '$amount ajoutés à votre solde',
    'ar': 'تمت إضافة $amount إلى رصيدك',
  });

  String amountRange(String min, String max) => _t({
    'en': 'From $min to $max',
    'ru': 'От $min до $max',
    'tj': 'Аз $min то $max',
    'es': 'De $min a $max',
    'de': 'Von $min bis $max',
    'fr': 'De $min à $max',
    'ar': 'من $min إلى $max',
  });

  String get accountSettings => _t(const {
    'en': 'Account settings',
    'ru': 'Настройки аккаунта',
    'tj': 'Танзимоти ҳисоб',
    'es': 'Ajustes de la cuenta',
    'de': 'Kontoeinstellungen',
    'fr': 'Paramètres du compte',
    'ar': 'إعدادات الحساب',
  });

  String get addEmail => _t(const {
    'en': 'Add email',
    'ru': 'Добавить эл. почту',
    'tj': 'Иловаи почтаи электронӣ',
    'es': 'Añadir correo',
    'de': 'E-Mail hinzufügen',
    'fr': 'Ajouter un e-mail',
    'ar': 'إضافة بريد إلكتروني',
  });

  String get instructions => _t(const {
    'en': 'Instructions',
    'ru': 'Инструкции',
    'tj': 'Дастурҳо',
    'es': 'Instrucciones',
    'de': 'Anleitungen',
    'fr': 'Instructions',
    'ar': 'الإرشادات',
  });

  String get noInstructions => _t(const {
    'en': 'No instructions yet',
    'ru': 'Инструкций пока нет',
    'tj': 'Ҳоло дастур нест',
    'es': 'Aún no hay instrucciones',
    'de': 'Noch keine Anleitungen',
    'fr': 'Aucune instruction pour le moment',
    'ar': 'لا توجد إرشادات بعد',
  });

  String get instructionsNotLoaded => _t(const {
    'en': 'Could not load the instructions.',
    'ru': 'Не удалось загрузить инструкции.',
    'tj': 'Дастурҳо бор нашуданд.',
    'es': 'No se pudieron cargar las instrucciones.',
    'de': 'Die Anleitungen konnten nicht geladen werden.',
    'fr': 'Impossible de charger les instructions.',
    'ar': 'تعذّر تحميل الإرشادات.',
  });

  String get videoCannotPlay => _t(const {
    'en': 'This video cannot be played in the app.',
    'ru': 'Это видео нельзя воспроизвести в приложении.',
    'tj': 'Ин видеоро дар барнома пахш кардан мумкин нест.',
    'es': 'Este vídeo no se puede reproducir en la app.',
    'de': 'Dieses Video kann in der App nicht abgespielt werden.',
    'fr': 'Cette vidéo ne peut pas être lue dans l’application.',
    'ar': 'لا يمكن تشغيل هذا الفيديو في التطبيق.',
  });

  String get openInYoutube => _t(const {
    'en': 'Open in YouTube',
    'ru': 'Открыть в YouTube',
    'tj': 'Дар YouTube кушоед',
    'es': 'Abrir en YouTube',
    'de': 'In YouTube öffnen',
    'fr': 'Ouvrir dans YouTube',
    'ar': 'فتح في YouTube',
  });

  String get helpAndContact => _t(const {
    'en': 'Help & contact us',
    'ru': 'Помощь и контакты',
    'tj': 'Кӯмак ва тамос',
    'es': 'Ayuda y contacto',
    'de': 'Hilfe & Kontakt',
    'fr': 'Aide et contact',
    'ar': 'المساعدة والتواصل',
  });

  String get termsAndConditions => _t(const {
    'en': 'Terms & Conditions',
    'ru': 'Условия использования',
    'tj': 'Шартҳои истифода',
    'es': 'Términos y condiciones',
    'de': 'AGB',
    'fr': 'Conditions générales',
    'ar': 'الشروط والأحكام',
  });

  String get previousPage => _t(const {
    'en': 'Prev',
    'ru': 'Назад',
    'tj': 'Қаблӣ',
    'es': 'Anterior',
    'de': 'Zurück',
    'fr': 'Préc.',
    'ar': 'السابق',
  });

  String get referAFriend => _t(const {
    'en': 'Refer a friend',
    'ru': 'Пригласить друга',
    'tj': 'Дӯстро даъват кунед',
    'es': 'Recomienda a un amigo',
    'de': 'Freund einladen',
    'fr': 'Parrainer un ami',
    'ar': 'ادعُ صديقًا',
  });

  String get referBannerTitle => _t(const {
    'en': 'Refer a friend, earn rewards 🎉',
    'ru': 'Пригласите друга и получите бонус 🎉',
    'tj': 'Дӯстро даъват кунед ва мукофот гиред 🎉',
    'es': 'Invita a un amigo y gana recompensas 🎉',
    'de': 'Lade Freunde ein und sichere dir Prämien 🎉',
    'fr': 'Parrainez un ami et gagnez des récompenses 🎉',
    'ar': 'ادعُ صديقًا واربح المكافآت 🎉',
  });

  String get shareYourCode => _t(const {
    'en': 'Share your referral code',
    'ru': 'Поделитесь реферальным кодом',
    'tj': 'Рамзи даъвати худро мубодила кунед',
    'es': 'Comparte tu código de referido',
    'de': 'Teile deinen Empfehlungscode',
    'fr': 'Partagez votre code de parrainage',
    'ar': 'شارك رمز الإحالة الخاص بك',
  });

  String get shareReferralCodeAction => _t(const {
    'en': 'Share referral code',
    'ru': 'Поделиться кодом',
    'tj': 'Мубодилаи рамзи даъват',
    'es': 'Compartir código de referido',
    'de': 'Empfehlungscode teilen',
    'fr': 'Partager le code de parrainage',
    'ar': 'مشاركة رمز الإحالة',
  });

  String get inviteFromContacts => _t(const {
    'en': 'Invite from contacts',
    'ru': 'Пригласить из контактов',
    'tj': 'Даъват аз тамосҳо',
    'es': 'Invitar desde contactos',
    'de': 'Aus Kontakten einladen',
    'fr': 'Inviter depuis les contacts',
    'ar': 'دعوة من جهات الاتصال',
  });

  String get secureCheckout => _t(const {
    'en': 'Secure Checkout',
    'ru': 'Безопасная оплата',
    'tj': 'Пардохти бехатар',
    'es': 'Pago seguro',
    'de': 'Sichere Zahlung',
    'fr': 'Paiement sécurisé',
    'ar': 'دفع آمن',
  });

  String get applyPromoCode => _t(const {
    'en': 'Apply a Promo Code',
    'ru': 'Промокод',
    'tj': 'Рамзи промо',
    'es': 'Aplicar código promocional',
    'de': 'Gutscheincode einlösen',
    'fr': 'Appliquer un code promo',
    'ar': 'تطبيق رمز ترويجي',
  });

  String get enterCode => _t(const {
    'en': 'Enter code',
    'ru': 'Введите код',
    'tj': 'Рамз',
    'es': 'Introduce el código',
    'de': 'Code eingeben',
    'fr': 'Saisir le code',
    'ar': 'أدخل الرمز',
  });

  String get apply => _t(const {
    'en': 'Apply',
    'ru': 'Применить',
    'tj': 'Истифода',
    'es': 'Aplicar',
    'de': 'Einlösen',
    'fr': 'Appliquer',
    'ar': 'تطبيق',
  });

  String get useBonusBalance => _t(const {
    'en': 'Use Bonus Balance',
    'ru': 'Использовать бонус',
    'tj': 'Истифодаи баланси бонусӣ',
    'es': 'Usar saldo de bonos',
    'de': 'Bonusguthaben nutzen',
    'fr': 'Utiliser le solde bonus',
    'ar': 'استخدام رصيد المكافآت',
  });

  String availableBalance(String amount) => _t({
    'en': 'Available: $amount',
    'ru': 'Доступно: $amount',
    'tj': 'Дастрас: $amount',
    'es': 'Disponible: $amount',
    'de': 'Verfügbar: $amount',
    'fr': 'Disponible : $amount',
    'ar': 'المتاح: $amount',
  });

  String get bonusShortfall => _t(const {
    'en':
        'Your balance is insufficient to pay the full price. The remaining amount will be billed to the payment method of your choice.',
    'ru':
        'Баланса не хватает на полную сумму. Остаток будет списан выбранным способом оплаты.',
    'tj':
        'Баланси шумо барои пардохти пурра кофӣ нест. Маблағи боқимонда бо тарзи пардохти интихобкардаи шумо гирифта мешавад.',
    'es':
        'Tu saldo no alcanza para pagar el precio completo. El resto se cobrará con el método de pago que elijas.',
    'de':
        'Dein Guthaben reicht nicht für den vollen Preis. Der Restbetrag wird über die gewählte Zahlungsmethode abgerechnet.',
    'fr':
        'Votre solde ne suffit pas pour payer la totalité. Le montant restant sera débité sur le moyen de paiement de votre choix.',
    'ar':
        'رصيدك غير كافٍ لدفع السعر بالكامل. سيُحصَّل المبلغ المتبقي بطريقة الدفع التي تختارها.',
  });

  String get addNewCard => _t(const {
    'en': 'Add a New Card',
    'ru': 'Добавить карту',
    'tj': 'Иловаи корти нав',
    'es': 'Añadir una tarjeta',
    'de': 'Neue Karte hinzufügen',
    'fr': 'Ajouter une carte',
    'ar': 'إضافة بطاقة جديدة',
  });

  String get checkout => _t(const {
    'en': 'Checkout',
    'ru': 'Оплатить',
    'tj': 'Пардохт кардан',
    'es': 'Pagar',
    'de': 'Bezahlen',
    'fr': 'Payer',
    'ar': 'الدفع',
  });

  String amountToPay(String amount) => _t({
    'en': 'Amount to be paid\n$amount',
    'ru': 'К оплате\n$amount',
    'tj': 'Барои пардохт\n$amount',
    'es': 'Importe a pagar\n$amount',
    'de': 'Zu zahlen\n$amount',
    'fr': 'Montant à payer\n$amount',
    'ar': 'المبلغ المطلوب\n$amount',
  });

  String get choosePaymentOption => _t(const {
    'en': 'Choose how to pay',
    'ru': 'Выберите способ оплаты',
    'tj': 'Тарзи пардохтро интихоб кунед',
    'es': 'Elige cómo pagar',
    'de': 'Zahlungsart wählen',
    'fr': 'Choisissez comment payer',
    'ar': 'اختر طريقة الدفع',
  });

  String get applePayHint => _t(const {
    'en': 'Tap Apple Pay on the next page',
    'ru': 'Нажмите Apple Pay на следующей странице',
    'tj': 'Дар саҳифаи навбатӣ Apple Pay-ро пахш кунед',
    'es': 'Pulsa Apple Pay en la página siguiente',
    'de': 'Tippe auf der nächsten Seite auf Apple Pay',
    'fr': 'Touchez Apple Pay sur la page suivante',
    'ar': 'اضغط على Apple Pay في الصفحة التالية',
  });

  String get cardPayment => _t(const {
    'en': 'Card payment',
    'ru': 'Оплата картой',
    'tj': 'Пардохт бо корт',
    'es': 'Pago con tarjeta',
    'de': 'Kartenzahlung',
    'fr': 'Paiement par carte',
    'ar': 'الدفع بالبطاقة',
  });

  String get cardPaymentHint => _t(const {
    'en': 'Enter your card on the secure Paysera page',
    'ru': 'Введите данные карты на защищённой странице Paysera',
    'tj': 'Маълумоти кортро дар саҳифаи бехатари Paysera ворид кунед',
    'es': 'Introduce tu tarjeta en la página segura de Paysera',
    'de': 'Gib deine Karte auf der sicheren Paysera-Seite ein',
    'fr': 'Saisissez votre carte sur la page sécurisée de Paysera',
    'ar': 'أدخل بيانات بطاقتك على صفحة Paysera الآمنة',
  });

  String get paymentComingSoon => _t(const {
    'en': 'Card payments will be available soon.',
    'ru': 'Оплата картой скоро будет доступна.',
    'tj': 'Пардохт бо корт ба зудӣ дастрас мешавад.',
    'es': 'Los pagos con tarjeta estarán disponibles pronto.',
    'de': 'Kartenzahlungen sind bald verfügbar.',
    'fr': 'Les paiements par carte seront bientôt disponibles.',
    'ar': 'ستتوفر الدفعات بالبطاقة قريبًا.',
  });

  String get continueWithBonus => _t(const {
    'en': 'Continue with bonus',
    'ru': 'Продолжить с бонусом',
    'tj': 'Идома бо бонус',
    'es': 'Continuar con el bono',
    'de': 'Mit Bonus fortfahren',
    'fr': 'Continuer avec le bonus',
    'ar': 'المتابعة بالمكافأة',
  });

  String get bonusCoversFull => _t(const {
    'en':
        'Your bonus covers this plan. Continue to place the order — no payment gateway needed.',
    'ru': 'Бонуса хватает на этот тариф. Оформите заказ без платёжного шлюза.',
    'tj':
        'Бонуси шумо барои ин нақша кофӣ аст. Фармоишро бе пардохти иловагӣ идома диҳед.',
    'es':
        'Tu bono cubre este plan. Continúa para hacer el pedido, sin pasarela de pago.',
    'de':
        'Dein Bonus deckt diesen Tarif ab. Bestelle einfach weiter – keine weitere Zahlung nötig.',
    'fr':
        'Votre bonus couvre ce forfait. Continuez pour commander, sans autre paiement.',
    'ar':
        'مكافأتك تغطي هذه الباقة. تابع لإتمام الطلب دون الحاجة إلى بوابة دفع.',
  });

  String get faqsTitle => _t(const {
    'en': 'FAQs',
    'ru': 'Частые вопросы',
    'tj': 'Саволҳои маъмул',
    'es': 'Preguntas frecuentes',
    'de': 'Häufige Fragen',
    'fr': 'FAQ',
    'ar': 'الأسئلة الشائعة',
  });

  String get liveChat => _t(const {
    'en': 'Live chat',
    'ru': 'Чат поддержки',
    'tj': 'Чати дастгирӣ',
    'es': 'Chat en vivo',
    'de': 'Live-Chat',
    'fr': 'Chat en direct',
    'ar': 'الدردشة المباشرة',
  });

  String get typeMessage => _t(const {
    'en': 'Type a message…',
    'ru': 'Напишите сообщение…',
    'tj': 'Паём нависед…',
    'es': 'Escribe un mensaje…',
    'de': 'Nachricht schreiben…',
    'fr': 'Écrivez un message…',
    'ar': 'اكتب رسالة…',
  });

  String get onlineNow => _t(const {
    'en': 'Online',
    'ru': 'Онлайн',
    'tj': 'Онлайн',
    'es': 'En línea',
    'de': 'Online',
    'fr': 'En ligne',
    'ar': 'متصل',
  });

  String get friendJoined => _t(const {
    'en': 'joined with your code · \$1 credit',
    'ru': 'присоединился по вашему коду · \$1',
    'tj': 'бо рамзи шумо ҳамроҳ шуд · \$1',
    'es': 'se unió con tu código · \$1 de crédito',
    'de': 'ist mit deinem Code beigetreten · \$1 Guthaben',
    'fr': 'a rejoint avec votre code · \$1 de crédit',
    'ar': 'انضم باستخدام رمزك · رصيد \u2066\$1\u2069',
  });

  String get simulateReferral => _t(const {
    'en': 'A friend just signed up',
    'ru': 'Друг только что зарегистрировался',
    'tj': 'Дӯстатон ҳозир ба қайд гирифта шуд',
    'es': 'Un amigo se acaba de registrar',
    'de': 'Ein Freund hat sich gerade registriert',
    'fr': 'Un ami vient de s’inscrire',
    'ar': 'سجّل أحد أصدقائك للتو',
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
    'es': 'Escanea con la cámara',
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
    'ar': 'الإعدادات ← خلوي ← إضافة eSIM ← رمز QR',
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
    'ru': 'Настройки → Сотовая связь',
    'tj': 'Танзимот → Алоқаи мобилӣ',
    'es': 'Ajustes → Datos móviles',
    'de': 'Einstellungen → Mobilfunk',
    'fr': 'Réglages → Données cellulaires',
    'ar': 'الإعدادات ← بيانات الجوال',
  });

  String get manualStep2 => _t(const {
    'en': 'Tap “Add eSIM” or “Add Cellular Plan”',
    'ru': 'Нажмите «Добавить eSIM»',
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
    'de': 'Auf deinen ersten eSIM-Kauf in diesem Monat',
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
    'ar': 'ادعُ أصدقاءك واحصل على \u2066\$3.50\u2069',
  });

  String get promoInviteSubtitle => _t(const {
    'ru': 'Поделитесь кодом — выигрывают оба',
    'tj': 'Рамзро мубодила кунед — ҳарду бурд мекунед',
    'en': 'Share your code and both of you win',
    'es': 'Comparte tu código y ambos ganan',
    'de': 'Teile deinen Code – ihr gewinnt beide',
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
    'de': '7 Tage Anrufguthaben geschenkt',
    'fr': '7 jours de crédit d’appels offerts',
    'ar': '7 أيام رصيد مكالمات على حسابنا',
  });

  // Errors

  String get errorNoConnection => _t(const {
    'en': 'Unable to reach the server. Check your internet connection.',
    'ru': 'Не удалось связаться с сервером. Проверьте подключение к интернету.',
    'tj': 'Ба сервер пайваст шудан нашуд. Пайвасти интернетро санҷед.',
    'es':
        'No se pudo conectar con el servidor. Comprueba tu conexión a internet.',
    'de': 'Der Server ist nicht erreichbar. Prüfe deine Internetverbindung.',
    'fr':
        'Impossible de joindre le serveur. Vérifiez votre connexion Internet.',
    'ar': 'تعذّر الوصول إلى الخادم. تحقق من اتصالك بالإنترنت.',
  });

  String get errorUnexpectedResponse => _t(const {
    'en': 'Unexpected server response.',
    'ru': 'Неожиданный ответ сервера.',
    'tj': 'Ҷавоби ғайричашмдошти сервер.',
    'es': 'Respuesta inesperada del servidor.',
    'de': 'Unerwartete Antwort des Servers.',
    'fr': 'Réponse inattendue du serveur.',
    'ar': 'استجابة غير متوقعة من الخادم.',
  });

  String get somethingWentWrong => _t(const {
    'en': 'Something went wrong. Please try again.',
    'ru': 'Что-то пошло не так. Попробуйте ещё раз.',
    'tj': 'Хатогӣ рӯй дод. Бори дигар кӯшиш кунед.',
    'es': 'Algo salió mal. Inténtalo de nuevo.',
    'de': 'Etwas ist schiefgelaufen. Bitte versuche es erneut.',
    'fr': 'Une erreur est survenue. Veuillez réessayer.',
    'ar': 'حدث خطأ ما. يرجى المحاولة مرة أخرى.',
  });

  String get signInFailed => _t(const {
    'en': 'Sign-in failed. Please try again.',
    'ru': 'Не удалось войти. Попробуйте ещё раз.',
    'tj': 'Ворид шудан нашуд. Бори дигар кӯшиш кунед.',
    'es': 'No se pudo iniciar sesión. Inténtalo de nuevo.',
    'de': 'Anmeldung fehlgeschlagen. Bitte versuche es erneut.',
    'fr': 'La connexion a échoué. Veuillez réessayer.',
    'ar': 'فشل تسجيل الدخول. يرجى المحاولة مرة أخرى.',
  });

  String get errorInvalidEmail => _t(const {
    'en': 'Enter a valid email address.',
    'ru': 'Введите корректный адрес электронной почты.',
    'tj': 'Суроғаи дурусти почтаи электрониро ворид кунед.',
    'es': 'Introduce un correo electrónico válido.',
    'de': 'Gib eine gültige E-Mail-Adresse ein.',
    'fr': 'Saisissez une adresse e-mail valide.',
    'ar': 'أدخل عنوان بريد إلكتروني صالحًا.',
  });

  String get errorUserDisabled => _t(const {
    'en': 'This account has been disabled.',
    'ru': 'Этот аккаунт отключён.',
    'tj': 'Ин ҳисоб ғайрифаъол карда шудааст.',
    'es': 'Esta cuenta ha sido desactivada.',
    'de': 'Dieses Konto wurde deaktiviert.',
    'fr': 'Ce compte a été désactivé.',
    'ar': 'تم تعطيل هذا الحساب.',
  });

  String get errorUserNotFound => _t(const {
    'en': 'No account found for that email.',
    'ru': 'Аккаунт с такой эл. почтой не найден.',
    'tj': 'Бо ин почта ҳисоб ёфт нашуд.',
    'es': 'No hay ninguna cuenta con ese correo.',
    'de': 'Kein Konto mit dieser E-Mail gefunden.',
    'fr': 'Aucun compte trouvé pour cet e-mail.',
    'ar': 'لا يوجد حساب بهذا البريد الإلكتروني.',
  });

  String get errorWrongCredentials => _t(const {
    'en': 'Incorrect email or password.',
    'ru': 'Неверная эл. почта или пароль.',
    'tj': 'Почта ё парол нодуруст аст.',
    'es': 'Correo o contraseña incorrectos.',
    'de': 'E-Mail oder Passwort ist falsch.',
    'fr': 'E-mail ou mot de passe incorrect.',
    'ar': 'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
  });

  String get errorEmailInUse => _t(const {
    'en': 'That email is already registered.',
    'ru': 'Эта эл. почта уже зарегистрирована.',
    'tj': 'Ин почта аллакай ба қайд гирифта шудааст.',
    'es': 'Ese correo ya está registrado.',
    'de': 'Diese E-Mail ist bereits registriert.',
    'fr': 'Cet e-mail est déjà enregistré.',
    'ar': 'هذا البريد الإلكتروني مسجّل بالفعل.',
  });

  String get errorWeakPassword => _t(const {
    'en': 'Password should be at least 6 characters.',
    'ru': 'Пароль должен содержать не менее 6 символов.',
    'tj': 'Парол бояд на камтар аз 6 аломат дошта бошад.',
    'es': 'La contraseña debe tener al menos 6 caracteres.',
    'de': 'Das Passwort muss mindestens 6 Zeichen lang sein.',
    'fr': 'Le mot de passe doit contenir au moins 6 caractères.',
    'ar': 'يجب ألا تقل كلمة المرور عن 6 أحرف.',
  });

  String get errorCheckInternet => _t(const {
    'en': 'Check your internet connection.',
    'ru': 'Проверьте подключение к интернету.',
    'tj': 'Пайвасти интернетро санҷед.',
    'es': 'Comprueba tu conexión a internet.',
    'de': 'Prüfe deine Internetverbindung.',
    'fr': 'Vérifiez votre connexion Internet.',
    'ar': 'تحقق من اتصالك بالإنترنت.',
  });

  String get errorSignInMethodDisabled => _t(const {
    'en': 'This sign-in method is not available.',
    'ru': 'Этот способ входа недоступен.',
    'tj': 'Ин тарзи воридшавӣ дастрас нест.',
    'es': 'Este método de inicio de sesión no está disponible.',
    'de': 'Diese Anmeldemethode ist nicht verfügbar.',
    'fr': 'Cette méthode de connexion n’est pas disponible.',
    'ar': 'طريقة تسجيل الدخول هذه غير متاحة.',
  });

  String get errorAccountExistsOtherMethod => _t(const {
    'en': 'An account already exists with this email. Sign in another way.',
    'ru': 'Аккаунт с этой эл. почтой уже существует. Войдите другим способом.',
    'tj': 'Ҳисоб бо ин почта аллакай вуҷуд дорад. Бо тарзи дигар ворид шавед.',
    'es': 'Ya existe una cuenta con este correo. Inicia sesión de otra forma.',
    'de':
        'Mit dieser E-Mail existiert bereits ein Konto. Melde dich auf andere Weise an.',
    'fr': 'Un compte existe déjà avec cet e-mail. Connectez-vous autrement.',
    'ar': 'يوجد حساب بهذا البريد الإلكتروني بالفعل. سجّل الدخول بطريقة أخرى.',
  });

  String get errorGoogleNotSetUp => _t(const {
    'en': 'Google sign-in is not set up for this version of the app.',
    'ru': 'Вход через Google не настроен для этой версии приложения.',
    'tj': 'Воридшавӣ бо Google барои ин версияи барнома танзим нашудааст.',
    'es':
        'El inicio de sesión con Google no está configurado en esta versión de la app.',
    'de': 'Die Google-Anmeldung ist für diese App-Version nicht eingerichtet.',
    'fr':
        'La connexion Google n’est pas configurée pour cette version de l’application.',
    'ar': 'تسجيل الدخول عبر Google غير مهيأ لهذا الإصدار من التطبيق.',
  });

  String loginUnavailable(String provider) => _t({
    'en': '$provider login is not available on this device.',
    'ru': 'Вход через $provider недоступен на этом устройстве.',
    'tj': 'Воридшавӣ бо $provider дар ин дастгоҳ дастрас нест.',
    'es': 'El acceso con $provider no está disponible en este dispositivo.',
    'de': 'Die Anmeldung mit $provider ist auf diesem Gerät nicht verfügbar.',
    'fr': 'La connexion avec $provider n’est pas disponible sur cet appareil.',
    'ar': 'تسجيل الدخول عبر $provider غير متاح على هذا الجهاز.',
  });

  String get appleLoginIphoneOnly => _t(const {
    'en': 'Apple login is available on iPhone only.',
    'ru': 'Вход через Apple доступен только на iPhone.',
    'tj': 'Воридшавӣ бо Apple танҳо дар iPhone дастрас аст.',
    'es': 'El acceso con Apple solo está disponible en iPhone.',
    'de': 'Die Apple-Anmeldung ist nur auf dem iPhone verfügbar.',
    'fr': 'La connexion Apple est disponible uniquement sur iPhone.',
    'ar': 'تسجيل الدخول عبر Apple متاح على iPhone فقط.',
  });

  String get signInToUpdateProfile => _t(const {
    'en': 'Sign in to update your profile.',
    'ru': 'Войдите, чтобы изменить профиль.',
    'tj': 'Барои таҳрири профил ворид шавед.',
    'es': 'Inicia sesión para actualizar tu perfil.',
    'de': 'Melde dich an, um dein Profil zu aktualisieren.',
    'fr': 'Connectez-vous pour modifier votre profil.',
    'ar': 'سجّل الدخول لتحديث ملفك الشخصي.',
  });

  String get signInToChangePassword => _t(const {
    'en': 'Sign in to change your password.',
    'ru': 'Войдите, чтобы сменить пароль.',
    'tj': 'Барои иваз кардани парол ворид шавед.',
    'es': 'Inicia sesión para cambiar tu contraseña.',
    'de': 'Melde dich an, um dein Passwort zu ändern.',
    'fr': 'Connectez-vous pour changer votre mot de passe.',
    'ar': 'سجّل الدخول لتغيير كلمة المرور.',
  });

  // Plans and checkout

  String get cancel => _t(const {
    'en': 'Cancel',
    'ru': 'Отмена',
    'tj': 'Бекор кардан',
    'es': 'Cancelar',
    'de': 'Abbrechen',
    'fr': 'Annuler',
    'ar': 'إلغاء',
  });

  String get packageNotFound => _t(const {
    'en': 'Package not found',
    'ru': 'Пакет не найден',
    'tj': 'Баста ёфт нашуд',
    'es': 'Paquete no encontrado',
    'de': 'Paket nicht gefunden',
    'fr': 'Forfait introuvable',
    'ar': 'الباقة غير موجودة',
  });

  String get package => _t(const {
    'en': 'Package',
    'ru': 'Пакет',
    'tj': 'Баста',
    'es': 'Paquete',
    'de': 'Paket',
    'fr': 'Forfait',
    'ar': 'الباقة',
  });

  String get packageCode => _t(const {
    'en': 'Package code',
    'ru': 'Код пакета',
    'tj': 'Рамзи баста',
    'es': 'Código del paquete',
    'de': 'Paketcode',
    'fr': 'Code du forfait',
    'ar': 'رمز الباقة',
  });

  String get validity => _t(const {
    'en': 'Validity',
    'ru': 'Срок действия',
    'tj': 'Мӯҳлати эътибор',
    'es': 'Validez',
    'de': 'Gültigkeit',
    'fr': 'Validité',
    'ar': 'الصلاحية',
  });

  String get price => _t(const {
    'en': 'Price',
    'ru': 'Цена',
    'tj': 'Нарх',
    'es': 'Precio',
    'de': 'Preis',
    'fr': 'Prix',
    'ar': 'السعر',
  });

  String get currency => _t(const {
    'en': 'Currency',
    'ru': 'Валюта',
    'tj': 'Асъор',
    'es': 'Moneda',
    'de': 'Währung',
    'fr': 'Devise',
    'ar': 'العملة',
  });

  String get discount => _t(const {
    'en': 'Discount',
    'ru': 'Скидка',
    'tj': 'Тахфиф',
    'es': 'Descuento',
    'de': 'Rabatt',
    'fr': 'Remise',
    'ar': 'الخصم',
  });

  String get countries => _t(const {
    'en': 'Countries',
    'ru': 'Страны',
    'tj': 'Кишварҳо',
    'es': 'Países',
    'de': 'Länder',
    'fr': 'Pays',
    'ar': 'الدول',
  });

  String get noPackages => _t(const {
    'en': 'No packages available for this destination.',
    'ru': 'Для этого направления нет доступных пакетов.',
    'tj': 'Барои ин самт баста дастрас нест.',
    'es': 'No hay paquetes disponibles para este destino.',
    'de': 'Für dieses Reiseziel sind keine Pakete verfügbar.',
    'fr': 'Aucun forfait disponible pour cette destination.',
    'ar': 'لا توجد باقات متاحة لهذه الوجهة.',
  });

  String get worldwideCoverage => _t(const {
    'en': 'Worldwide coverage',
    'ru': 'Покрытие по всему миру',
    'tj': 'Фарогирии тамоми ҷаҳон',
    'es': 'Cobertura mundial',
    'de': 'Weltweite Abdeckung',
    'fr': 'Couverture mondiale',
    'ar': 'تغطية عالمية',
  });

  String get stayConnectedAnywhere => _t(const {
    'en': 'Stay connected. Anywhere.',
    'ru': 'Всегда на связи. Везде.',
    'tj': 'Ҳамеша дар тамос. Дар ҳама ҷо.',
    'es': 'Siempre conectado. En todas partes.',
    'de': 'Immer verbunden. Überall.',
    'fr': 'Restez connecté. Partout.',
    'ar': 'ابقَ على اتصال. في أي مكان.',
  });

  String get goGlobal => _t(const {
    'en': 'Go global',
    'ru': 'Выбрать',
    'tj': 'Интихоб',
    'es': 'Ver planes',
    'de': 'Ansehen',
    'fr': 'Découvrir',
    'ar': 'تصفّح',
  });

  String get promoAlreadyUsed => _t(const {
    'en': 'You have already used a promo code.',
    'ru': 'Вы уже использовали промокод.',
    'tj': 'Шумо аллакай рамзи промо истифода кардаед.',
    'es': 'Ya has usado un código promocional.',
    'de': 'Du hast bereits einen Gutscheincode verwendet.',
    'fr': 'Vous avez déjà utilisé un code promo.',
    'ar': 'لقد استخدمت رمزًا ترويجيًا من قبل.',
  });

  String get promoInvalid => _t(const {
    'en': 'Invalid promo code',
    'ru': 'Недействительный промокод',
    'tj': 'Рамзи промо нодуруст аст',
    'es': 'Código promocional no válido',
    'de': 'Ungültiger Gutscheincode',
    'fr': 'Code promo non valide',
    'ar': 'الرمز الترويجي غير صالح',
  });

  String get promoApplied => _t(const {
    'en': 'Promo code applied',
    'ru': 'Промокод применён',
    'tj': 'Рамзи промо қабул шуд',
    'es': 'Código promocional aplicado',
    'de': 'Gutscheincode eingelöst',
    'fr': 'Code promo appliqué',
    'ar': 'تم تطبيق الرمز الترويجي',
  });

  String promoAppliedBonus(int mb) => _t({
    'en': 'Promo applied · $mb MB bonus',
    'ru': 'Промокод применён · бонус $mb MB',
    'tj': 'Рамзи промо қабул шуд · бонус $mb MB',
    'es': 'Código aplicado · $mb MB de bono',
    'de': 'Gutschein eingelöst · $mb MB Bonus',
    'fr': 'Code appliqué · $mb MB de bonus',
    'ar': 'تم تطبيق الرمز · مكافأة $mb MB',
  });

  String get esimReady => _t(const {
    'en': 'Your eSIM is ready!',
    'ru': 'Ваша eSIM готова!',
    'tj': 'eSIM-и шумо омода аст!',
    'es': '¡Tu eSIM está lista!',
    'de': 'Deine eSIM ist bereit!',
    'fr': 'Votre eSIM est prête !',
    'ar': 'شريحة eSIM جاهزة!',
  });

  String get esimReadyHint => _t(const {
    'en': 'Install it now to stay connected when you land.',
    'ru': 'Установите её сейчас, чтобы быть на связи сразу после приземления.',
    'tj': 'Онро ҳозир насб кунед, то ҳангоми фуруд омадан дар тамос бошед.',
    'es': 'Instálala ahora para estar conectado al aterrizar.',
    'de': 'Installiere sie jetzt, damit du nach der Landung verbunden bist.',
    'fr': 'Installez-la maintenant pour être connecté dès l’atterrissage.',
    'ar': 'ثبّتها الآن لتبقى على اتصال عند وصولك.',
  });

  String get dataOnlyPlan => _t(const {
    'en': 'Data only',
    'ru': 'Только интернет',
    'tj': 'Танҳо интернет',
    'es': 'Solo datos',
    'de': 'Nur Daten',
    'fr': 'Données uniquement',
    'ar': 'بيانات فقط',
  });

  String get connectWifiBeforeInstall => _t(const {
    'en': 'Connect to Wi-Fi before installing. It takes about a minute.',
    'ru': 'Перед установкой подключитесь к Wi-Fi. Это займёт около минуты.',
    'tj': 'Пеш аз насб ба Wi-Fi пайваст шавед. Насб тақрибан як дақиқа мегирад.',
    'es': 'Conéctate a una red Wi-Fi antes de instalarla. Tarda alrededor de un minuto.',
    'de': 'Verbinde dich vor der Installation mit WLAN. Sie dauert etwa eine Minute.',
    'fr': 'Connectez-vous au Wi-Fi avant l’installation. Cela prend environ une minute.',
    'ar': 'اتصل بشبكة Wi-Fi قبل التثبيت. يستغرق الأمر نحو دقيقة.',
  });

  String get installNow => _t(const {
    'en': 'Install now',
    'ru': 'Установить сейчас',
    'tj': 'Ҳозир насб кунед',
    'es': 'Instalar ahora',
    'de': 'Jetzt installieren',
    'fr': 'Installer maintenant',
    'ar': 'ثبّت الآن',
  });

  String get goToMyEsims => _t(const {
    'en': 'Go to My eSIMs',
    'ru': 'Перейти в «Мои eSIM»',
    'tj': 'Ба eSIM-ҳои ман',
    'es': 'Ir a Mis eSIM',
    'de': 'Zu meinen eSIMs',
    'fr': 'Voir mes eSIM',
    'ar': 'الانتقال إلى شرائح eSIM',
  });

  // My eSIMs

  String get buyPlan => _t(const {
    'en': 'Buy plan',
    'ru': 'Купить тариф',
    'tj': 'Харидани нақша',
    'es': 'Comprar plan',
    'de': 'Tarif kaufen',
    'fr': 'Acheter un forfait',
    'ar': 'شراء باقة',
  });

  String get browsePlans => _t(const {
    'en': 'Browse plans',
    'ru': 'Смотреть тарифы',
    'tj': 'Дидани нақшаҳо',
    'es': 'Ver planes',
    'de': 'Tarife ansehen',
    'fr': 'Voir les forfaits',
    'ar': 'تصفّح الباقات',
  });

  String get browsePlansHint => _t(const {
    'en': 'Browse plans and stay connected abroad.',
    'ru': 'Выберите тариф и оставайтесь на связи за границей.',
    'tj': 'Нақшаро интихоб кунед ва дар хориҷа дар тамос бошед.',
    'es': 'Explora los planes y mantente conectado en el extranjero.',
    'de': 'Entdecke Tarife und bleib im Ausland verbunden.',
    'fr': 'Parcourez les forfaits et restez connecté à l’étranger.',
    'ar': 'تصفّح الباقات وابقَ على اتصال في الخارج.',
  });

  String get statusActive => _t(const {
    'en': 'Active',
    'ru': 'Активна',
    'tj': 'Фаъол',
    'es': 'Activa',
    'de': 'Aktiv',
    'fr': 'Active',
    'ar': 'نشطة',
  });

  String get statusInactive => _t(const {
    'en': 'Inactive',
    'ru': 'Неактивна',
    'tj': 'Ғайрифаъол',
    'es': 'Inactiva',
    'de': 'Inaktiv',
    'fr': 'Inactive',
    'ar': 'غير نشطة',
  });

  String get statusExpired => _t(const {
    'en': 'Expired',
    'ru': 'Истекла',
    'tj': 'Мӯҳлаташ гузашт',
    'es': 'Caducada',
    'de': 'Abgelaufen',
    'fr': 'Expirée',
    'ar': 'منتهية',
  });

  String get esimNotFound => _t(const {
    'en': 'eSIM not found',
    'ru': 'eSIM не найдена',
    'tj': 'eSIM ёфт нашуд',
    'es': 'eSIM no encontrada',
    'de': 'eSIM nicht gefunden',
    'fr': 'eSIM introuvable',
    'ar': 'شريحة eSIM غير موجودة',
  });

  String get dataLeft => _t(const {
    'en': 'left',
    'ru': 'осталось',
    'tj': 'боқӣ монд',
    'es': 'restantes',
    'de': 'übrig',
    'fr': 'restants',
    'ar': 'متبقية',
  });

  String dataUsedOf(String used, String total) => _t({
    'en': '$used of $total used',
    'ru': 'Использовано $used из $total',
    'tj': '$used аз $total истифода шуд',
    'es': '$used de $total usados',
    'de': '$used von $total genutzt',
    'fr': '$used sur $total utilisés',
    'ar': 'تم استخدام $used من $total',
  });

  String dataRemainingOf(String total) => _t({
    'en': 'remaining of $total',
    'ru': 'осталось из $total',
    'tj': 'боқимонда аз $total',
    'es': 'restantes de $total',
    'de': 'übrig von $total',
    'fr': 'restants sur $total',
    'ar': 'المتبقي من $total',
  });

  String dataUsed(String used) => _t({
    'en': '$used used',
    'ru': 'Использовано $used',
    'tj': '$used истифода шуд',
    'es': '$used usados',
    'de': '$used genutzt',
    'fr': '$used utilisés',
    'ar': 'تم استخدام $used',
  });

  String daysLeftShort(int count) => _t({
    'en': '${count}d left',
    'ru': 'Ещё $count дн.',
    'tj': '$count рӯз монд',
    'es': 'Quedan $count d',
    'de': 'Noch $count T.',
    'fr': '$count j restants',
    'ar': 'متبقٍ $count ي',
  });

  // Devices and profile

  String appVersion(String version) => _t({
    'en': 'Ver. $version',
    'ru': 'Версия $version',
    'tj': 'Версияи $version',
    'es': 'Versión $version',
    'de': 'Version $version',
    'fr': 'Version $version',
    'ar': 'الإصدار $version',
  });

  String get otherBrands => _t(const {
    'en': 'Other',
    'ru': 'Другие',
    'tj': 'Дигарон',
    'es': 'Otros',
    'de': 'Andere',
    'fr': 'Autres',
    'ar': 'أخرى',
  });

  String deviceSeries(String models) => _t({
    'en': '$models series',
    'ru': 'Серия $models',
    'tj': 'Силсилаи $models',
    'es': 'Serie $models',
    'de': '$models Serie',
    'fr': 'Série $models',
    'ar': 'سلسلة $models',
  });

  String deviceSeriesAndNewer(String models) => _t({
    'en': '$models series and newer',
    'ru': 'Серии $models и новее',
    'tj': 'Силсилаи $models ва навтар',
    'es': 'Series $models y posteriores',
    'de': '$models Serie und neuer',
    'fr': 'Séries $models et ultérieures',
    'ar': 'سلسلة $models والأحدث',
  });

  String deviceSinceYear(String model, int year) => _t({
    'en': '$model ($year and newer)',
    'ru': '$model ($year и новее)',
    'tj': '$model ($year ва навтар)',
    'es': '$model ($year y posteriores)',
    'de': '$model ($year und neuer)',
    'fr': '$model ($year et ultérieurs)',
    'ar': '$model ($year والأحدث)',
  });

  // Support

  String get supportAutoReply => _t(const {
    'en': 'Thanks! An agent will reply shortly.',
    'ru': 'Спасибо! Оператор скоро ответит.',
    'tj': 'Ташаккур! Мутахассис ба зудӣ ҷавоб медиҳад.',
    'es': '¡Gracias! Un agente responderá en breve.',
    'de': 'Danke! Ein Mitarbeiter antwortet in Kürze.',
    'fr': 'Merci ! Un agent vous répondra sous peu.',
    'ar': 'شكرًا! سيرد عليك أحد الموظفين قريبًا.',
  });

  String get supportDemoGreeting => _t(const {
    'en': 'Hi Alex! How can we help you today?',
    'ru': 'Привет, Алекс! Чем можем помочь?',
    'tj': 'Салом, Алекс! Имрӯз чӣ кӯмак карда метавонем?',
    'es': '¡Hola, Alex! ¿En qué podemos ayudarte hoy?',
    'de': 'Hallo Alex! Wie können wir dir heute helfen?',
    'fr': 'Bonjour Alex ! Comment pouvons-nous vous aider ?',
    'ar': 'مرحبًا أليكس! كيف يمكننا مساعدتك اليوم؟',
  });

  String get supportDemoQuestion => _t(const {
    'en': 'I need help installing my Japan eSIM on iPhone.',
    'ru': 'Помогите установить eSIM для Японии на iPhone.',
    'tj': 'Барои насби eSIM-и Ҷопон дар iPhone кӯмак лозим аст.',
    'es': 'Necesito ayuda para instalar mi eSIM de Japón en el iPhone.',
    'de':
        'Ich brauche Hilfe bei der Installation meiner Japan-eSIM auf dem iPhone.',
    'fr': 'J’ai besoin d’aide pour installer mon eSIM Japon sur iPhone.',
    'ar': 'أحتاج إلى مساعدة في تثبيت شريحة eSIM الخاصة باليابان على iPhone.',
  });

  String get supportDemoAnswer => _t(const {
    'en':
        'Sure — go to Settings → Cellular → Add eSIM, then scan the QR from the Install screen. Want me to walk you through it step by step?',
    'ru':
        'Конечно! Откройте «Настройки» → «Сотовая связь» → «Добавить eSIM» и отсканируйте QR-код с экрана установки. Провести вас по шагам?',
    'tj':
        'Албатта! «Танзимот» → «Алоқаи мобилӣ» → «Иловаи eSIM»-ро кушоед ва QR-ро аз экрани насб скан кунед. Қадам ба қадам фаҳмонам?',
    'es':
        'Claro: ve a Ajustes → Datos móviles → Añadir eSIM y escanea el QR de la pantalla de instalación. ¿Quieres que te guíe paso a paso?',
    'de':
        'Klar: Öffne Einstellungen → Mobilfunk → eSIM hinzufügen und scanne den QR-Code vom Installationsbildschirm. Soll ich dich Schritt für Schritt begleiten?',
    'fr':
        'Bien sûr : ouvrez Réglages → Données cellulaires → Ajouter une eSIM, puis scannez le QR de l’écran d’installation. Voulez-vous que je vous guide pas à pas ?',
    'ar':
        'بالتأكيد، انتقل إلى الإعدادات ← خلوي ← إضافة eSIM، ثم امسح رمز QR من شاشة التثبيت. هل تريد أن أرشدك خطوة بخطوة؟',
  });

  String get faqDevicesQuestion => _t(const {
    'en': 'Which devices support eSIM?',
    'ru': 'Какие устройства поддерживают eSIM?',
    'tj': 'Кадом дастгоҳҳо eSIM-ро дастгирӣ мекунанд?',
    'es': '¿Qué dispositivos son compatibles con eSIM?',
    'de': 'Welche Geräte unterstützen eSIM?',
    'fr': 'Quels appareils prennent en charge l’eSIM ?',
    'ar': 'ما الأجهزة التي تدعم eSIM؟',
  });

  String get faqDevicesAnswer => _t(const {
    'en':
        'Most iPhones from XS onward, Google Pixel 3+, Samsung Galaxy S20+, and many recent flagships. Dial *#06#: if you see an EID, your phone has eSIM. The in-app check finds eSIM hardware but cannot detect a carrier lock, may be wrong for iPhones from mainland China, and does not guarantee that a specific eSIM can be installed.',
    'ru':
        'Большинство iPhone начиная с XS, Google Pixel 3+, Samsung Galaxy S20+ и многие новые флагманы. Наберите *#06#: если отображается EID, в телефоне есть eSIM. Проверка в приложении находит модуль eSIM, но не определяет блокировку оператора, может ошибаться для iPhone из материкового Китая и не гарантирует установку конкретной eSIM.',
    'tj':
        'Аксари iPhone-ҳо аз XS сар карда, Google Pixel 3+, Samsung Galaxy S20+ ва бисёр флагманҳои нав. *#06#-ро чинед: агар EID-ро бинед, телефони шумо eSIM дорад. Санҷиши барнома модули eSIM-ро меёбад, аммо қулфи операторро муайян намекунад, барои iPhone-ҳои Чини материкӣ метавонад хато кунад ва насби eSIM-и мушаххасро кафолат намедиҳад.',
    'es':
        'La mayoría de los iPhone desde el XS, Google Pixel 3+, Samsung Galaxy S20+ y muchos modelos recientes. Marca *#06#: si ves un EID, tu teléfono tiene eSIM. La comprobación de la app detecta el hardware eSIM, pero no el bloqueo de operador, puede fallar con iPhone de China continental y no garantiza que se pueda instalar una eSIM concreta.',
    'de':
        'Die meisten iPhones ab XS, Google Pixel 3+, Samsung Galaxy S20+ und viele neuere Spitzenmodelle. Wähle *#06#: Wenn eine EID erscheint, hat dein Telefon eSIM. Die Prüfung in der App erkennt eSIM-Hardware, aber keinen SIM-Lock, kann bei iPhones aus Festlandchina falsch liegen und garantiert nicht, dass eine bestimmte eSIM installiert werden kann.',
    'fr':
        'La plupart des iPhone à partir du XS, Google Pixel 3+, Samsung Galaxy S20+ et de nombreux modèles récents. Composez *#06# : si un EID s’affiche, votre téléphone dispose de l’eSIM. La vérification dans l’application détecte le matériel eSIM mais pas un verrouillage opérateur, peut se tromper pour les iPhone de Chine continentale et ne garantit pas l’installation d’une eSIM donnée.',
    'ar':
        'معظم أجهزة iPhone من XS فأحدث، وGoogle Pixel 3+، وSamsung Galaxy S20+، والعديد من الهواتف الرائدة الحديثة. اطلب *#06#: إذا ظهر رقم EID فهاتفك يدعم eSIM. يكتشف الفحص داخل التطبيق مكوّنات eSIM لكنه لا يكتشف قفل المشغّل، وقد يخطئ مع أجهزة iPhone من البر الرئيسي للصين، ولا يضمن إمكانية تثبيت شريحة eSIM معيّنة.',
  });

  String get faqInstallQuestion => _t(const {
    'en': 'How does eSIM installation work?',
    'ru': 'Как установить eSIM?',
    'tj': 'eSIM чӣ тавр насб мешавад?',
    'es': '¿Cómo se instala la eSIM?',
    'de': 'Wie funktioniert die eSIM-Installation?',
    'fr': 'Comment installer l’eSIM ?',
    'ar': 'كيف يتم تثبيت eSIM؟',
  });

  String get faqInstallAnswer => _t(const {
    'en':
        'After purchase, scan the QR code in Settings → Cellular → Add eSIM, or enter the SM-DP+ address and activation code manually.',
    'ru':
        'После покупки отсканируйте QR-код в меню «Настройки» → «Сотовая связь» → «Добавить eSIM» или введите адрес SM-DP+ и код активации вручную.',
    'tj':
        'Пас аз харид QR-кодро дар «Танзимот» → «Алоқаи мобилӣ» → «Иловаи eSIM» скан кунед ё суроғаи SM-DP+ ва рамзи фаъолсозиро дастӣ ворид намоед.',
    'es':
        'Después de la compra, escanea el código QR en Ajustes → Datos móviles → Añadir eSIM, o introduce manualmente la dirección SM-DP+ y el código de activación.',
    'de':
        'Scanne nach dem Kauf den QR-Code unter Einstellungen → Mobilfunk → eSIM hinzufügen oder gib die SM-DP+-Adresse und den Aktivierungscode manuell ein.',
    'fr':
        'Après l’achat, scannez le QR code dans Réglages → Données cellulaires → Ajouter une eSIM, ou saisissez manuellement l’adresse SM-DP+ et le code d’activation.',
    'ar':
        'بعد الشراء، امسح رمز QR من الإعدادات ← خلوي ← إضافة eSIM، أو أدخل عنوان SM-DP+ ورمز التفعيل يدويًا.',
  });

  String get faqStartQuestion => _t(const {
    'en': 'When does my plan start?',
    'ru': 'Когда начинает действовать тариф?',
    'tj': 'Нақшаи ман кай оғоз мешавад?',
    'es': '¿Cuándo empieza mi plan?',
    'de': 'Wann beginnt mein Tarif?',
    'fr': 'Quand mon forfait commence-t-il ?',
    'ar': 'متى تبدأ باقتي؟',
  });

  String get faqStartAnswer => _t(const {
    'en':
        'Validity typically begins when the eSIM first connects to a supported network in the destination country — not at purchase time.',
    'ru':
        'Срок действия обычно начинается, когда eSIM впервые подключается к поддерживаемой сети в стране назначения, а не в момент покупки.',
    'tj':
        'Мӯҳлат одатан вақте оғоз мешавад, ки eSIM бори аввал дар кишвари таъинот ба шабакаи мувофиқ пайваст мегардад, на ҳангоми харид.',
    'es':
        'La validez suele empezar cuando la eSIM se conecta por primera vez a una red compatible en el país de destino, no en el momento de la compra.',
    'de':
        'Die Laufzeit beginnt in der Regel, wenn sich die eSIM im Zielland zum ersten Mal mit einem unterstützten Netz verbindet – nicht beim Kauf.',
    'fr':
        'La validité commence généralement lorsque l’eSIM se connecte pour la première fois à un réseau compatible dans le pays de destination, et non au moment de l’achat.',
    'ar':
        'تبدأ الصلاحية عادةً عند اتصال eSIM لأول مرة بشبكة مدعومة في بلد الوجهة، وليس عند الشراء.',
  });

  String get faqRefundQuestion => _t(const {
    'en': 'What is your refund policy?',
    'ru': 'Каковы условия возврата?',
    'tj': 'Шартҳои баргардонидани маблағ чӣ гунаанд?',
    'es': '¿Cuál es la política de reembolso?',
    'de': 'Wie lauten die Erstattungsbedingungen?',
    'fr': 'Quelle est votre politique de remboursement ?',
    'ar': 'ما سياسة استرداد الأموال؟',
  });

  String get faqRefundAnswer => _t(const {
    'en':
        'Unused eSIMs that have never been installed can be refunded within 30 days. Partially used or activated plans are non-refundable.',
    'ru':
        'За неиспользованные eSIM, которые ни разу не устанавливались, можно вернуть деньги в течение 30 дней. Частично использованные или активированные тарифы возврату не подлежат.',
    'tj':
        'Маблағи eSIM-ҳои истифоданашуда, ки ҳеҷ гоҳ насб нашудаанд, дар давоми 30 рӯз баргардонида мешавад. Нақшаҳои қисман истифодашуда ё фаъолшуда баргардонида намешаванд.',
    'es':
        'Las eSIM sin usar que nunca se hayan instalado se pueden reembolsar en un plazo de 30 días. Los planes activados o usados parcialmente no son reembolsables.',
    'de':
        'Unbenutzte eSIMs, die nie installiert wurden, können innerhalb von 30 Tagen erstattet werden. Teilweise genutzte oder aktivierte Tarife sind nicht erstattungsfähig.',
    'fr':
        'Les eSIM inutilisées et jamais installées peuvent être remboursées sous 30 jours. Les forfaits activés ou partiellement utilisés ne sont pas remboursables.',
    'ar':
        'يمكن استرداد قيمة شرائح eSIM غير المستخدمة التي لم تُثبَّت مطلقًا خلال 30 يومًا. الباقات المفعّلة أو المستخدمة جزئيًا غير قابلة للاسترداد.',
  });

  String get faqTopUpQuestion => _t(const {
    'en': 'Can I top up an existing eSIM?',
    'ru': 'Можно ли пополнить существующую eSIM?',
    'tj': 'Оё eSIM-и мавҷударо пур кардан мумкин аст?',
    'es': '¿Puedo recargar una eSIM existente?',
    'de': 'Kann ich eine vorhandene eSIM aufladen?',
    'fr': 'Puis-je recharger une eSIM existante ?',
    'ar': 'هل يمكنني إعادة شحن eSIM حالية؟',
  });

  String get faqTopUpAnswer => _t(const {
    'en':
        'Yes. Open My eSIMs, select the plan, and tap Top-up to add more data without installing a new profile.',
    'ru':
        'Да. Откройте «Мои eSIM», выберите тариф и нажмите «Пополнить», чтобы добавить трафик без установки нового профиля.',
    'tj':
        'Бале. «eSIM-ҳои ман»-ро кушоед, нақшаро интихоб кунед ва «Пур кардан»-ро пахш намоед, то бе насби профили нав интернет илова кунед.',
    'es':
        'Sí. Abre Mis eSIM, elige el plan y pulsa Recargar para añadir más datos sin instalar un perfil nuevo.',
    'de':
        'Ja. Öffne „Meine eSIMs“, wähle den Tarif und tippe auf „Aufladen“, um mehr Daten hinzuzufügen, ohne ein neues Profil zu installieren.',
    'fr':
        'Oui. Ouvrez Mes eSIM, sélectionnez le forfait et touchez Recharger pour ajouter des données sans installer de nouveau profil.',
    'ar':
        'نعم. افتح شرائح eSIM، واختر الباقة، ثم اضغط إعادة الشحن لإضافة المزيد من البيانات دون تثبيت ملف جديد.',
  });

  // Phone

  String get phoneCalls => _t(const {
    'en': 'Calls',
    'ru': 'Звонки',
    'tj': 'Зангҳо',
    'es': 'Llamadas',
    'de': 'Anrufe',
    'fr': 'Appels',
    'ar': 'المكالمات',
  });

  String get phoneMessages => _t(const {
    'en': 'Messages',
    'ru': 'Сообщения',
    'tj': 'Паёмҳо',
    'es': 'Mensajes',
    'de': 'Nachrichten',
    'fr': 'Messages',
    'ar': 'الرسائل',
  });

  String get phoneContacts => _t(const {
    'en': 'Contacts',
    'ru': 'Контакты',
    'tj': 'Тамосҳо',
    'es': 'Contactos',
    'de': 'Kontakte',
    'fr': 'Contacts',
    'ar': 'جهات الاتصال',
  });

  String get getYourNumber => _t(const {
    'en': 'Get your eSIMo number',
    'ru': 'Получите номер eSIMo',
    'tj': 'Рақами eSIMo гиред',
    'es': 'Consigue tu número eSIMo',
    'de': 'Hol dir deine eSIMo-Nummer',
    'fr': 'Obtenez votre numéro eSIMo',
    'ar': 'احصل على رقم eSIMo',
  });

  String secondNumberHint(String price) => _t({
    'en': 'A second phone number for calls & SMS — from $price',
    'ru': 'Второй номер для звонков и SMS — от $price',
    'tj': 'Рақами дуюм барои зангҳо ва SMS — аз $price',
    'es': 'Un segundo número para llamadas y SMS, desde $price',
    'de': 'Eine Zweitnummer für Anrufe und SMS – ab $price',
    'fr': 'Un second numéro pour appels et SMS, à partir de $price',
    'ar': 'رقم ثانٍ للمكالمات والرسائل القصيرة ابتداءً من $price',
  });

  String get chooseNumber => _t(const {
    'en': 'Choose a number',
    'ru': 'Выберите номер',
    'tj': 'Рақамро интихоб кунед',
    'es': 'Elige un número',
    'de': 'Nummer wählen',
    'fr': 'Choisir un numéro',
    'ar': 'اختر رقمًا',
  });

  String get numberCopied => _t(const {
    'en': 'Number copied',
    'ru': 'Номер скопирован',
    'tj': 'Рақам нусхабардорӣ шуд',
    'es': 'Número copiado',
    'de': 'Nummer kopiert',
    'fr': 'Numéro copié',
    'ar': 'تم نسخ الرقم',
  });

  String callCredit(String amount) => _t({
    'en': '$amount call credit',
    'ru': '$amount на звонки',
    'tj': '$amount барои зангҳо',
    'es': '$amount para llamadas',
    'de': '$amount Anrufguthaben',
    'fr': '$amount de crédit d’appel',
    'ar': 'رصيد مكالمات $amount',
  });

  String get addFunds => _t(const {
    'en': 'Add funds',
    'ru': 'Пополнить',
    'tj': 'Пур кардан',
    'es': 'Añadir fondos',
    'de': 'Aufladen',
    'fr': 'Ajouter des fonds',
    'ar': 'إضافة رصيد',
  });

  String demoAction(String action) => _t({
    'en': '$action (demo)',
    'ru': '$action (демо)',
    'tj': '$action (намоиш)',
    'es': '$action (demo)',
    'de': '$action (Demo)',
    'fr': '$action (démo)',
    'ar': '$action (تجريبي)',
  });

  String get searchContacts => _t(const {
    'en': 'Search contacts',
    'ru': 'Поиск контактов',
    'tj': 'Ҷустуҷӯи тамосҳо',
    'es': 'Buscar contactos',
    'de': 'Kontakte suchen',
    'fr': 'Rechercher des contacts',
    'ar': 'البحث في جهات الاتصال',
  });

  String perMonth(String price) => _t({
    'en': '$price/mo',
    'ru': '$price/мес.',
    'tj': '$price/моҳ',
    'es': '$price/mes',
    'de': '$price/Monat',
    'fr': '$price/mois',
    'ar': '$price/شهر',
  });

  String get selectNumber => _t(const {
    'en': 'Select a number',
    'ru': 'Выберите номер',
    'tj': 'Рақамро интихоб кунед',
    'es': 'Selecciona un número',
    'de': 'Nummer auswählen',
    'fr': 'Sélectionnez un numéro',
    'ar': 'حدّد رقمًا',
  });

  String get getNumber => _t(const {
    'en': 'Get number',
    'ru': 'Получить номер',
    'tj': 'Гирифтани рақам',
    'es': 'Obtener número',
    'de': 'Nummer holen',
    'fr': 'Obtenir le numéro',
    'ar': 'احصل على الرقم',
  });

  String numberActivated(String number) => _t({
    'en': 'Number $number activated',
    'ru': 'Номер $number активирован',
    'tj': 'Рақами $number фаъол шуд',
    'es': 'Número $number activado',
    'de': 'Nummer $number aktiviert',
    'fr': 'Numéro $number activé',
    'ar': 'تم تفعيل الرقم $number',
  });

  String get conversationNotFound => _t(const {
    'en': 'Conversation not found',
    'ru': 'Переписка не найдена',
    'tj': 'Сӯҳбат ёфт нашуд',
    'es': 'Conversación no encontrada',
    'de': 'Unterhaltung nicht gefunden',
    'fr': 'Conversation introuvable',
    'ar': 'المحادثة غير موجودة',
  });

  String messageSent(String text) => _t({
    'en': 'Sent: $text',
    'ru': 'Отправлено: $text',
    'tj': 'Фиристода шуд: $text',
    'es': 'Enviado: $text',
    'de': 'Gesendet: $text',
    'fr': 'Envoyé : $text',
    'ar': 'تم الإرسال: $text',
  });

  String get keypad => _t(const {
    'en': 'Keypad',
    'ru': 'Клавиатура',
    'tj': 'Клавиатура',
    'es': 'Teclado',
    'de': 'Tastenfeld',
    'fr': 'Clavier',
    'ar': 'لوحة المفاتيح',
  });

  String get enterNumber => _t(const {
    'en': 'Enter number',
    'ru': 'Введите номер',
    'tj': 'Рақамро ворид кунед',
    'es': 'Introduce el número',
    'de': 'Nummer eingeben',
    'fr': 'Saisir le numéro',
    'ar': 'أدخل الرقم',
  });

  String callingNumber(String number) => _t({
    'en': 'Calling $number…',
    'ru': 'Звоним $number…',
    'tj': 'Занг ба $number…',
    'es': 'Llamando a $number…',
    'de': '$number wird angerufen…',
    'fr': 'Appel de $number…',
    'ar': 'جارٍ الاتصال بـ $number…',
  });

  String get callSettings => _t(const {
    'en': 'Call settings',
    'ru': 'Настройки звонков',
    'tj': 'Танзимоти зангҳо',
    'es': 'Ajustes de llamadas',
    'de': 'Anrufeinstellungen',
    'fr': 'Paramètres d’appel',
    'ar': 'إعدادات المكالمات',
  });

  String get callForwarding => _t(const {
    'en': 'Call forwarding',
    'ru': 'Переадресация',
    'tj': 'Равонасозии зангҳо',
    'es': 'Desvío de llamadas',
    'de': 'Rufumleitung',
    'fr': 'Renvoi d’appel',
    'ar': 'تحويل المكالمات',
  });

  String get forwardIncomingCalls => _t(const {
    'en': 'Forward incoming calls',
    'ru': 'Переадресовывать входящие',
    'tj': 'Равона кардани зангҳои воридотӣ',
    'es': 'Desviar llamadas entrantes',
    'de': 'Eingehende Anrufe umleiten',
    'fr': 'Renvoyer les appels entrants',
    'ar': 'تحويل المكالمات الواردة',
  });

  String get forwardIncomingHint => _t(const {
    'en': 'Route calls to another number',
    'ru': 'Направлять звонки на другой номер',
    'tj': 'Зангҳоро ба рақами дигар равона кунед',
    'es': 'Envía las llamadas a otro número',
    'de': 'Anrufe an eine andere Nummer leiten',
    'fr': 'Rediriger les appels vers un autre numéro',
    'ar': 'توجيه المكالمات إلى رقم آخر',
  });

  String get destinationNumber => _t(const {
    'en': 'Destination number',
    'ru': 'Номер для переадресации',
    'tj': 'Рақами таъинот',
    'es': 'Número de destino',
    'de': 'Zielnummer',
    'fr': 'Numéro de destination',
    'ar': 'رقم الوجهة',
  });

  String get callerId => _t(const {
    'en': 'Caller ID',
    'ru': 'Определитель номера',
    'tj': 'Намоиши рақам',
    'es': 'Identificador de llamadas',
    'de': 'Anrufer-ID',
    'fr': 'Identification de l’appelant',
    'ar': 'هوية المتصل',
  });

  String get showMyNumber => _t(const {
    'en': 'Show my eSIMo number',
    'ru': 'Показывать мой номер eSIMo',
    'tj': 'Рақами eSIMo-и маро нишон диҳед',
    'es': 'Mostrar mi número eSIMo',
    'de': 'Meine eSIMo-Nummer anzeigen',
    'fr': 'Afficher mon numéro eSIMo',
    'ar': 'إظهار رقم eSIMo الخاص بي',
  });

  String showNumber(String number) => _t({
    'en': 'Show $number',
    'ru': 'Показывать $number',
    'tj': '$number нишон дода шавад',
    'es': 'Mostrar $number',
    'de': '$number anzeigen',
    'fr': 'Afficher $number',
    'ar': 'إظهار $number',
  });

  String get showAsPrivate => _t(const {
    'en': 'Show as private',
    'ru': 'Скрывать номер',
    'tj': 'Ҳамчун махфӣ нишон диҳед',
    'es': 'Mostrar como privado',
    'de': 'Als privat anzeigen',
    'fr': 'Afficher comme privé',
    'ar': 'إظهار كرقم خاص',
  });

  String esimStatus(EsimStatus status) => switch (status) {
    EsimStatus.active => statusActive,
    EsimStatus.inactive => statusInactive,
    EsimStatus.expired => statusExpired,
  };

  // Counts

  /// Picks the plural form. Russian needs one/few/many and Arabic also a dual;
  /// the other languages use [one] and [many].
  String _plural(
    int n, {
    required String one,
    required String many,
    String? two,
    String? few,
  }) {
    switch (appLanguage) {
      case AppLanguage.ru:
        final mod10 = n % 10;
        final mod100 = n % 100;
        if (mod10 == 1 && mod100 != 11) return one;
        if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
          return few ?? many;
        }
        return many;
      case AppLanguage.ar:
        if (n == 1) return one;
        if (n == 2) return two ?? many;
        final mod100 = n % 100;
        if (mod100 >= 3 && mod100 <= 10) return few ?? many;
        return many;
      case AppLanguage.fr:
        return n <= 1 ? one : many;
      case AppLanguage.en:
      case AppLanguage.tj:
      case AppLanguage.es:
      case AppLanguage.de:
        return n == 1 ? one : many;
    }
  }

  String days(int n) => _t({
    'en': _plural(n, one: '1 day', many: '$n days'),
    'ru': _plural(n, one: '$n день', few: '$n дня', many: '$n дней'),
    'tj': '$n рӯз',
    'es': _plural(n, one: '1 día', many: '$n días'),
    'de': _plural(n, one: '1 Tag', many: '$n Tage'),
    'fr': _plural(n, one: '$n jour', many: '$n jours'),
    'ar': _plural(
      n,
      one: 'يوم واحد',
      two: 'يومان',
      few: '$n أيام',
      many: '$n يومًا',
    ),
  });

  String countriesCount(int n) => _t({
    'en': _plural(n, one: '1 country', many: '$n countries'),
    'ru': _plural(n, one: '$n страна', few: '$n страны', many: '$n стран'),
    'tj': '$n кишвар',
    'es': _plural(n, one: '1 país', many: '$n países'),
    'de': _plural(n, one: '1 Land', many: '$n Länder'),
    'fr': '$n pays',
    'ar': _plural(
      n,
      one: 'دولة واحدة',
      two: 'دولتان',
      few: '$n دول',
      many: '$n دولة',
    ),
  });

  String availableInCountries(int n) => _t({
    'en': _plural(
      n,
      one: 'Available in 1 country',
      many: 'Available in $n countries',
    ),
    'ru': _plural(
      n,
      one: 'Доступно в $n стране',
      many: 'Доступно в $n странах',
    ),
    'tj': 'Дар $n кишвар дастрас',
    'es': _plural(
      n,
      one: 'Disponible en 1 país',
      many: 'Disponible en $n países',
    ),
    'de': _plural(
      n,
      one: 'Verfügbar in 1 Land',
      many: 'Verfügbar in $n Ländern',
    ),
    'fr': 'Disponible dans $n pays',
    'ar': _plural(
      n,
      one: 'متاح في دولة واحدة',
      two: 'متاح في دولتين',
      few: 'متاح في $n دول',
      many: 'متاح في $n دولة',
    ),
  });

  /// For example "iPad Air (3rd gen and newer)".
  String deviceSinceGeneration(String model, int generation) {
    final ordinal = switch (generation) {
      1 => '1st',
      2 => '2nd',
      3 => '3rd',
      _ => '${generation}th',
    };
    return _t({
      'en': '$model ($ordinal gen and newer)',
      'ru': '$model ($generation-го поколения и новее)',
      'tj': '$model (насли $generation ва навтар)',
      'es': '$model ($generation.ª gen. y posteriores)',
      'de': '$model ($generation. Gen. und neuer)',
      'fr': '$model (génération $generation et ultérieures)',
      'ar': '$model (الجيل $generation والأحدث)',
    });
  }

  // Dates

  /// intl has no Tajik, so its names are listed here.
  static const _tajikMonths = [
    'янв', 'фев', 'мар', 'апр', 'май', 'июн', //
    'июл', 'авг', 'сен', 'окт', 'ноя', 'дек',
  ];

  bool get _isTajik => appLanguage == AppLanguage.tj;

  String _date(DateFormat Function(String locale) format, DateTime dt) {
    // The app's Material delegate loads the date data of its languages.
    final locale = DateFormat.localeExists(_l) ? _l : 'en_US';
    // Western digits, like every other number in the app.
    return (format(locale)..useNativeDigits = false).format(dt);
  }

  String time(DateTime dt) => _isTajik
      ? DateFormat('HH:mm', 'en_US').format(dt)
      : _date(DateFormat.jm, dt);

  String shortDate(DateTime dt) => _isTajik
      ? '${dt.day} ${_tajikMonths[dt.month - 1]} ${dt.year}'
      : _date(DateFormat.yMMMd, dt);

  String dateTime(DateTime dt) {
    final day = _isTajik
        ? '${dt.day} ${_tajikMonths[dt.month - 1]}'
        : _date(DateFormat.MMMd, dt);
    return '$day · ${time(dt)}';
  }

  String callDuration(Duration d) {
    final minute = _t(const {
      'en': 'm',
      'ru': ' мин',
      'tj': ' дақ',
      'es': ' min',
      'de': ' Min.',
      'fr': ' min',
      'ar': ' د',
    });
    final second = _t(const {
      'en': 's',
      'ru': ' с',
      'tj': ' с',
      'es': ' s',
      'de': ' Sek.',
      'fr': ' s',
      'ar': ' ث',
    });
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    if (m == 0) return '$s$second';
    return '$m$minute ${s.toString().padLeft(2, '0')}$second';
  }

  // Names that come from data

  String _lookup(Map<String, Map<String, String>> table, String key) {
    final entry = table[key];
    return entry == null ? key : _t(entry);
  }

  String regionName(String id) => _lookup(_regionNames, id);

  /// Built-in plan names. Names from the server are shown as they are.
  String planName(String name) => _lookup(_planNames, name);

  /// The server sends either its own text or a category such as "top_up". The
  /// parts of "Cashback · Japan" are translated one by one.
  String transactionTitle(String title) => title
      .split(' · ')
      .map(
        (part) => _transactionTitles.containsKey(part)
            ? _lookup(_transactionTitles, part)
            : placeName(part),
      )
      .join(' · ');

  /// Translates an English country or region name. Other text is unchanged.
  String placeName(String english) {
    for (final entry in countryNames.values) {
      if (entry['en'] == english) return _t(entry);
    }
    for (final entry in _regionNames.values) {
      if (entry['en'] == english) return _t(entry);
    }
    return english;
  }

  String countryName(String id) {
    final entry = countryNames[id];
    return entry == null ? id.toUpperCase() : _t(entry);
  }

  /// Sample chat messages and the automatic reply follow the app language.
  /// Anything the user typed is unchanged.
  String supportMessage(String body) => switch (body) {
    'supportDemoGreeting' => supportDemoGreeting,
    'supportDemoQuestion' => supportDemoQuestion,
    'supportDemoAnswer' => supportDemoAnswer,
    'supportAutoReply' => supportAutoReply,
    _ => body,
  };

  List<({String question, String answer})> get faqs => [
    (question: faqDevicesQuestion, answer: faqDevicesAnswer),
    (question: faqInstallQuestion, answer: faqInstallAnswer),
    (question: faqStartQuestion, answer: faqStartAnswer),
    (question: faqRefundQuestion, answer: faqRefundAnswer),
    (question: faqTopUpQuestion, answer: faqTopUpAnswer),
  ];
}

const _planNames = <String, Map<String, String>>{
  'Starter': {
    'en': 'Starter',
    'ru': 'Стартовый',
    'tj': 'Оғозӣ',
    'es': 'Inicial',
    'de': 'Einsteiger',
    'fr': 'Découverte',
    'ar': 'المبتدئ',
  },
  'Explorer': {
    'en': 'Explorer',
    'ru': 'Исследователь',
    'tj': 'Сайёҳ',
    'es': 'Explorador',
    'de': 'Entdecker',
    'fr': 'Explorateur',
    'ar': 'المستكشف',
  },
  'Traveler': {
    'en': 'Traveler',
    'ru': 'Путешественник',
    'tj': 'Мусофир',
    'es': 'Viajero',
    'de': 'Reisender',
    'fr': 'Voyageur',
    'ar': 'المسافر',
  },
  'Nomad': {
    'en': 'Nomad',
    'ru': 'Кочевник',
    'tj': 'Бодиянишин',
    'es': 'Nómada',
    'de': 'Nomade',
    'fr': 'Nomade',
    'ar': 'الرحّالة',
  },
  'Value': {
    'en': 'Value',
    'ru': 'Выгодный',
    'tj': 'Фоидаовар',
    'es': 'Ahorro',
    'de': 'Sparpaket',
    'fr': 'Économique',
    'ar': 'التوفير',
  },
  'Regional Lite': {
    'en': 'Regional Lite',
    'ru': 'Региональный Лайт',
    'tj': 'Минтақавии Лайт',
    'es': 'Regional Lite',
    'de': 'Regional Lite',
    'fr': 'Régional Lite',
    'ar': 'إقليمي لايت',
  },
  'Regional Plus': {
    'en': 'Regional Plus',
    'ru': 'Региональный Плюс',
    'tj': 'Минтақавии Плюс',
    'es': 'Regional Plus',
    'de': 'Regional Plus',
    'fr': 'Régional Plus',
    'ar': 'إقليمي بلس',
  },
  'Global Lite': {
    'en': 'Global Lite',
    'ru': 'Глобальный Лайт',
    'tj': 'Глобалии Лайт',
    'es': 'Global Lite',
    'de': 'Global Lite',
    'fr': 'Mondial Lite',
    'ar': 'عالمي لايت',
  },
  'Global Pro': {
    'en': 'Global Pro',
    'ru': 'Глобальный Про',
    'tj': 'Глобалии Про',
    'es': 'Global Pro',
    'de': 'Global Pro',
    'fr': 'Mondial Pro',
    'ar': 'عالمي برو',
  },
};

const _transactionTitles = <String, Map<String, String>>{
  'Cashback': {
    'en': 'Cashback',
    'ru': 'Кэшбэк',
    'tj': 'Кэшбэк',
    'es': 'Cashback',
    'de': 'Cashback',
    'fr': 'Cashback',
    'ar': 'استرداد نقدي',
  },
  'Applied to order': {
    'en': 'Applied to order',
    'ru': 'Оплата заказа',
    'tj': 'Пардохти фармоиш',
    'es': 'Aplicado al pedido',
    'de': 'Für Bestellung verwendet',
    'fr': 'Appliqué à la commande',
    'ar': 'مستخدم في طلب',
  },
  'Referral bonus': {
    'en': 'Referral bonus',
    'ru': 'Бонус за приглашение',
    'tj': 'Бонус барои даъват',
    'es': 'Bono por referido',
    'de': 'Empfehlungsbonus',
    'fr': 'Bonus de parrainage',
    'ar': 'مكافأة إحالة',
  },
  'Card payment': {
    'en': 'Card payment',
    'ru': 'Оплата картой',
    'tj': 'Пардохт бо корт',
    'es': 'Pago con tarjeta',
    'de': 'Kartenzahlung',
    'fr': 'Paiement par carte',
    'ar': 'دفع بالبطاقة',
  },
  'Wallet': {
    'en': 'Wallet',
    'ru': 'Кошелёк',
    'tj': 'Ҳамён',
    'es': 'Monedero',
    'de': 'Wallet',
    'fr': 'Portefeuille',
    'ar': 'المحفظة',
  },
  'Wallet credit': {
    'en': 'Wallet credit',
    'ru': 'Зачисление на баланс',
    'tj': 'Воридот ба баланс',
    'es': 'Abono en saldo',
    'de': 'Gutschrift',
    'fr': 'Crédit du solde',
    'ar': 'إيداع في الرصيد',
  },
  'Wallet debit': {
    'en': 'Wallet debit',
    'ru': 'Списание с баланса',
    'tj': 'Хароҷот аз баланс',
    'es': 'Cargo en saldo',
    'de': 'Abbuchung',
    'fr': 'Débit du solde',
    'ar': 'خصم من الرصيد',
  },
  'Wallet top-up': {
    'en': 'Wallet top-up',
    'ru': 'Пополнение баланса',
    'tj': 'Пур кардани баланс',
    'es': 'Recarga de saldo',
    'de': 'Guthaben aufgeladen',
    'fr': 'Recharge du solde',
    'ar': 'شحن الرصيد',
  },
  'Top up': {
    'en': 'Top up',
    'ru': 'Пополнение',
    'tj': 'Пур кардан',
    'es': 'Recarga',
    'de': 'Aufladung',
    'fr': 'Recharge',
    'ar': 'إعادة شحن',
  },
  'Refund': {
    'en': 'Refund',
    'ru': 'Возврат',
    'tj': 'Баргардонидан',
    'es': 'Reembolso',
    'de': 'Erstattung',
    'fr': 'Remboursement',
    'ar': 'استرداد',
  },
  'Purchase': {
    'en': 'Purchase',
    'ru': 'Покупка',
    'tj': 'Харид',
    'es': 'Compra',
    'de': 'Kauf',
    'fr': 'Achat',
    'ar': 'شراء',
  },
};

const _regionNames = <String, Map<String, String>>{
  'europe': {
    'en': 'Europe',
    'ru': 'Европа',
    'tj': 'Аврупо',
    'es': 'Europa',
    'de': 'Europa',
    'fr': 'Europe',
    'ar': 'أوروبا',
  },
  'north-america': {
    'en': 'North America',
    'ru': 'Северная Америка',
    'tj': 'Амрикои Шимолӣ',
    'es': 'Norteamérica',
    'de': 'Nordamerika',
    'fr': 'Amérique du Nord',
    'ar': 'أمريكا الشمالية',
  },
  'middle-east': {
    'en': 'Middle East',
    'ru': 'Ближний Восток',
    'tj': 'Шарқи Наздик',
    'es': 'Oriente Medio',
    'de': 'Naher Osten',
    'fr': 'Moyen-Orient',
    'ar': 'الشرق الأوسط',
  },
  'asia': {
    'en': 'Asia',
    'ru': 'Азия',
    'tj': 'Осиё',
    'es': 'Asia',
    'de': 'Asien',
    'fr': 'Asie',
    'ar': 'آسيا',
  },
  'south-america': {
    'en': 'South America',
    'ru': 'Южная Америка',
    'tj': 'Амрикои Ҷанубӣ',
    'es': 'Sudamérica',
    'de': 'Südamerika',
    'fr': 'Amérique du Sud',
    'ar': 'أمريكا الجنوبية',
  },
  'africa': {
    'en': 'Africa',
    'ru': 'Африка',
    'tj': 'Африқо',
    'es': 'África',
    'de': 'Afrika',
    'fr': 'Afrique',
    'ar': 'أفريقيا',
  },
};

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
