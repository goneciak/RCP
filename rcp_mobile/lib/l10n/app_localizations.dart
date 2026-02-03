import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pl.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pl'),
  ];

  /// Application title
  ///
  /// In pl, this message translates to:
  /// **'System RCP'**
  String get appTitle;

  /// No description provided for @login.
  ///
  /// In pl, this message translates to:
  /// **'Zaloguj się'**
  String get login;

  /// No description provided for @email.
  ///
  /// In pl, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In pl, this message translates to:
  /// **'Hasło'**
  String get password;

  /// No description provided for @loginButton.
  ///
  /// In pl, this message translates to:
  /// **'Zaloguj'**
  String get loginButton;

  /// No description provided for @logout.
  ///
  /// In pl, this message translates to:
  /// **'Wyloguj się'**
  String get logout;

  /// No description provided for @logoutConfirm.
  ///
  /// In pl, this message translates to:
  /// **'Czy na pewno chcesz się wylogować?'**
  String get logoutConfirm;

  /// No description provided for @cancel.
  ///
  /// In pl, this message translates to:
  /// **'Anuluj'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In pl, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @save.
  ///
  /// In pl, this message translates to:
  /// **'Zapisz'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In pl, this message translates to:
  /// **'Usuń'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In pl, this message translates to:
  /// **'Edytuj'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj'**
  String get add;

  /// No description provided for @close.
  ///
  /// In pl, this message translates to:
  /// **'Zamknij'**
  String get close;

  /// No description provided for @yes.
  ///
  /// In pl, this message translates to:
  /// **'Tak'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In pl, this message translates to:
  /// **'Nie'**
  String get no;

  /// No description provided for @loading.
  ///
  /// In pl, this message translates to:
  /// **'Ładowanie...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In pl, this message translates to:
  /// **'Błąd'**
  String get error;

  /// No description provided for @success.
  ///
  /// In pl, this message translates to:
  /// **'Sukces'**
  String get success;

  /// No description provided for @search.
  ///
  /// In pl, this message translates to:
  /// **'Szukaj'**
  String get search;

  /// No description provided for @filter.
  ///
  /// In pl, this message translates to:
  /// **'Filtruj'**
  String get filter;

  /// No description provided for @refresh.
  ///
  /// In pl, this message translates to:
  /// **'Odśwież'**
  String get refresh;

  /// No description provided for @back.
  ///
  /// In pl, this message translates to:
  /// **'Wstecz'**
  String get back;

  /// No description provided for @next.
  ///
  /// In pl, this message translates to:
  /// **'Dalej'**
  String get next;

  /// No description provided for @previous.
  ///
  /// In pl, this message translates to:
  /// **'Wstecz'**
  String get previous;

  /// No description provided for @submit.
  ///
  /// In pl, this message translates to:
  /// **'Wyślij'**
  String get submit;

  /// No description provided for @confirm.
  ///
  /// In pl, this message translates to:
  /// **'Potwierdź'**
  String get confirm;

  /// No description provided for @reset.
  ///
  /// In pl, this message translates to:
  /// **'Resetuj'**
  String get reset;

  /// No description provided for @clear.
  ///
  /// In pl, this message translates to:
  /// **'Wyczyść'**
  String get clear;

  /// No description provided for @apply.
  ///
  /// In pl, this message translates to:
  /// **'Zastosuj'**
  String get apply;

  /// No description provided for @home.
  ///
  /// In pl, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @profile.
  ///
  /// In pl, this message translates to:
  /// **'Mój profil'**
  String get profile;

  /// No description provided for @settings.
  ///
  /// In pl, this message translates to:
  /// **'Ustawienia'**
  String get settings;

  /// No description provided for @employees.
  ///
  /// In pl, this message translates to:
  /// **'Pracownicy'**
  String get employees;

  /// No description provided for @attendance.
  ///
  /// In pl, this message translates to:
  /// **'Obecność'**
  String get attendance;

  /// No description provided for @leaves.
  ///
  /// In pl, this message translates to:
  /// **'Urlopy'**
  String get leaves;

  /// No description provided for @cards.
  ///
  /// In pl, this message translates to:
  /// **'Karty RFID'**
  String get cards;

  /// No description provided for @invites.
  ///
  /// In pl, this message translates to:
  /// **'Zaproszenia'**
  String get invites;

  /// No description provided for @statistics.
  ///
  /// In pl, this message translates to:
  /// **'Statystyki'**
  String get statistics;

  /// No description provided for @employmentTypes.
  ///
  /// In pl, this message translates to:
  /// **'Typy zatrudnienia'**
  String get employmentTypes;

  /// No description provided for @holidays.
  ///
  /// In pl, this message translates to:
  /// **'Kalendarz świąt'**
  String get holidays;

  /// No description provided for @workdayAdjustments.
  ///
  /// In pl, this message translates to:
  /// **'Korekty dni roboczych'**
  String get workdayAdjustments;

  /// No description provided for @settingsTitle.
  ///
  /// In pl, this message translates to:
  /// **'Ustawienia'**
  String get settingsTitle;

  /// No description provided for @appearance.
  ///
  /// In pl, this message translates to:
  /// **'Wygląd'**
  String get appearance;

  /// No description provided for @language.
  ///
  /// In pl, this message translates to:
  /// **'Język'**
  String get language;

  /// No description provided for @themeLight.
  ///
  /// In pl, this message translates to:
  /// **'Jasny'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In pl, this message translates to:
  /// **'Ciemny'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In pl, this message translates to:
  /// **'Zgodny z systemem'**
  String get themeSystem;

  /// No description provided for @themeLightDesc.
  ///
  /// In pl, this message translates to:
  /// **'Zawsze jasny motyw'**
  String get themeLightDesc;

  /// No description provided for @themeDarkDesc.
  ///
  /// In pl, this message translates to:
  /// **'Zawsze ciemny motyw'**
  String get themeDarkDesc;

  /// No description provided for @themeSystemDesc.
  ///
  /// In pl, this message translates to:
  /// **'Automatycznie dopasowany do systemu'**
  String get themeSystemDesc;

  /// No description provided for @polish.
  ///
  /// In pl, this message translates to:
  /// **'Polski'**
  String get polish;

  /// No description provided for @english.
  ///
  /// In pl, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @aboutApp.
  ///
  /// In pl, this message translates to:
  /// **'O aplikacji'**
  String get aboutApp;

  /// No description provided for @appVersion.
  ///
  /// In pl, this message translates to:
  /// **'Wersja aplikacji'**
  String get appVersion;

  /// No description provided for @appDescription.
  ///
  /// In pl, this message translates to:
  /// **'RCP - Rejestracja Czasu Pracy'**
  String get appDescription;

  /// No description provided for @appSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'System zarządzania czasem pracy'**
  String get appSubtitle;

  /// No description provided for @myAttendance.
  ///
  /// In pl, this message translates to:
  /// **'Moja obecność'**
  String get myAttendance;

  /// No description provided for @monthlyReport.
  ///
  /// In pl, this message translates to:
  /// **'Raport miesięczny'**
  String get monthlyReport;

  /// No description provided for @employeeList.
  ///
  /// In pl, this message translates to:
  /// **'Lista pracowników'**
  String get employeeList;

  /// No description provided for @employeeDetails.
  ///
  /// In pl, this message translates to:
  /// **'Szczegóły pracownika'**
  String get employeeDetails;

  /// No description provided for @addEmployee.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj pracownika'**
  String get addEmployee;

  /// No description provided for @editEmployee.
  ///
  /// In pl, this message translates to:
  /// **'Edytuj pracownika'**
  String get editEmployee;

  /// No description provided for @deleteEmployee.
  ///
  /// In pl, this message translates to:
  /// **'Usuń pracownika'**
  String get deleteEmployee;

  /// No description provided for @deleteEmployeeConfirm.
  ///
  /// In pl, this message translates to:
  /// **'Czy na pewno chcesz usunąć tego pracownika?'**
  String get deleteEmployeeConfirm;

  /// No description provided for @firstName.
  ///
  /// In pl, this message translates to:
  /// **'Imię'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In pl, this message translates to:
  /// **'Nazwisko'**
  String get lastName;

  /// No description provided for @middleName.
  ///
  /// In pl, this message translates to:
  /// **'Drugie imię'**
  String get middleName;

  /// No description provided for @fullName.
  ///
  /// In pl, this message translates to:
  /// **'Imię i nazwisko'**
  String get fullName;

  /// No description provided for @accountInfo.
  ///
  /// In pl, this message translates to:
  /// **'Informacje o koncie'**
  String get accountInfo;

  /// No description provided for @employeeInfo.
  ///
  /// In pl, this message translates to:
  /// **'Dane pracownika'**
  String get employeeInfo;

  /// No description provided for @currentEmployment.
  ///
  /// In pl, this message translates to:
  /// **'Aktualne zatrudnienie'**
  String get currentEmployment;

  /// No description provided for @employmentHistory.
  ///
  /// In pl, this message translates to:
  /// **'Historia zatrudnienia'**
  String get employmentHistory;

  /// No description provided for @username.
  ///
  /// In pl, this message translates to:
  /// **'Nazwa użytkownika'**
  String get username;

  /// No description provided for @displayName.
  ///
  /// In pl, this message translates to:
  /// **'Nazwa wyświetlana'**
  String get displayName;

  /// No description provided for @createdAt.
  ///
  /// In pl, this message translates to:
  /// **'Data utworzenia'**
  String get createdAt;

  /// No description provided for @status.
  ///
  /// In pl, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @active.
  ///
  /// In pl, this message translates to:
  /// **'Aktywny'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In pl, this message translates to:
  /// **'Nieaktywny'**
  String get inactive;

  /// No description provided for @activeEmployment.
  ///
  /// In pl, this message translates to:
  /// **'AKTYWNE'**
  String get activeEmployment;

  /// No description provided for @actions.
  ///
  /// In pl, this message translates to:
  /// **'Akcje'**
  String get actions;

  /// No description provided for @editProfile.
  ///
  /// In pl, this message translates to:
  /// **'Edytuj profil'**
  String get editProfile;

  /// No description provided for @changePassword.
  ///
  /// In pl, this message translates to:
  /// **'Zmień hasło'**
  String get changePassword;

  /// No description provided for @oldPassword.
  ///
  /// In pl, this message translates to:
  /// **'Stare hasło'**
  String get oldPassword;

  /// No description provided for @newPassword.
  ///
  /// In pl, this message translates to:
  /// **'Nowe hasło'**
  String get newPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In pl, this message translates to:
  /// **'Potwierdź nowe hasło'**
  String get confirmPassword;

  /// No description provided for @passwordMinLength.
  ///
  /// In pl, this message translates to:
  /// **'Hasło musi mieć minimum 6 znaków'**
  String get passwordMinLength;

  /// No description provided for @passwordsNotMatch.
  ///
  /// In pl, this message translates to:
  /// **'Nowe hasła nie są identyczne'**
  String get passwordsNotMatch;

  /// No description provided for @passwordChanged.
  ///
  /// In pl, this message translates to:
  /// **'Hasło zostało zmienione'**
  String get passwordChanged;

  /// No description provided for @profileUpdated.
  ///
  /// In pl, this message translates to:
  /// **'Profil zaktualizowany'**
  String get profileUpdated;

  /// No description provided for @updateError.
  ///
  /// In pl, this message translates to:
  /// **'Błąd aktualizacji'**
  String get updateError;

  /// No description provided for @employmentType.
  ///
  /// In pl, this message translates to:
  /// **'Typ zatrudnienia'**
  String get employmentType;

  /// No description provided for @workingHours.
  ///
  /// In pl, this message translates to:
  /// **'Godziny pracy'**
  String get workingHours;

  /// No description provided for @hoursPerDay.
  ///
  /// In pl, this message translates to:
  /// **'godzin/dzień'**
  String get hoursPerDay;

  /// No description provided for @startDate.
  ///
  /// In pl, this message translates to:
  /// **'Data rozpoczęcia'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In pl, this message translates to:
  /// **'Data zakończenia'**
  String get endDate;

  /// No description provided for @endDateOptional.
  ///
  /// In pl, this message translates to:
  /// **'Data zakończenia (opcjonalnie)'**
  String get endDateOptional;

  /// No description provided for @undetermined.
  ///
  /// In pl, this message translates to:
  /// **'Nieokreślona'**
  String get undetermined;

  /// No description provided for @assignEmployment.
  ///
  /// In pl, this message translates to:
  /// **'Przypisz zatrudnienie'**
  String get assignEmployment;

  /// No description provided for @employmentAssigned.
  ///
  /// In pl, this message translates to:
  /// **'Zatrudnienie przypisane'**
  String get employmentAssigned;

  /// No description provided for @employmentAssignError.
  ///
  /// In pl, this message translates to:
  /// **'Błąd przypisywania zatrudnienia'**
  String get employmentAssignError;

  /// No description provided for @assignCard.
  ///
  /// In pl, this message translates to:
  /// **'Przypisz kartę'**
  String get assignCard;

  /// No description provided for @cardNumber.
  ///
  /// In pl, this message translates to:
  /// **'Numer karty'**
  String get cardNumber;

  /// No description provided for @cardKey.
  ///
  /// In pl, this message translates to:
  /// **'Klucz karty'**
  String get cardKey;

  /// No description provided for @selectEmployee.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz pracownika'**
  String get selectEmployee;

  /// No description provided for @cardAssigned.
  ///
  /// In pl, this message translates to:
  /// **'Karta przypisana!'**
  String get cardAssigned;

  /// No description provided for @cardAssignError.
  ///
  /// In pl, this message translates to:
  /// **'Błąd przypisywania karty'**
  String get cardAssignError;

  /// No description provided for @cardInfo.
  ///
  /// In pl, this message translates to:
  /// **'Informacje o kartach RFID'**
  String get cardInfo;

  /// No description provided for @cardInfoDesc.
  ///
  /// In pl, this message translates to:
  /// **'• Każdy pracownik może mieć wiele kart\\n• Karty są używane do rejestracji czasu pracy\\n• Numer karty musi być unikalny w systemie'**
  String get cardInfoDesc;

  /// No description provided for @cardNumberTooShort.
  ///
  /// In pl, this message translates to:
  /// **'Numer karty za krótki'**
  String get cardNumberTooShort;

  /// No description provided for @enterCardNumber.
  ///
  /// In pl, this message translates to:
  /// **'Podaj numer karty'**
  String get enterCardNumber;

  /// No description provided for @cardNumberHint.
  ///
  /// In pl, this message translates to:
  /// **'np. CARD-001 lub kod RFID'**
  String get cardNumberHint;

  /// No description provided for @uniqueCardId.
  ///
  /// In pl, this message translates to:
  /// **'Unikalny identyfikator karty RFID'**
  String get uniqueCardId;

  /// No description provided for @numberOfCards.
  ///
  /// In pl, this message translates to:
  /// **'Liczba kart'**
  String get numberOfCards;

  /// No description provided for @sendInvite.
  ///
  /// In pl, this message translates to:
  /// **'Wyślij zaproszenie'**
  String get sendInvite;

  /// No description provided for @inviteEmail.
  ///
  /// In pl, this message translates to:
  /// **'Email zaproszenia'**
  String get inviteEmail;

  /// No description provided for @role.
  ///
  /// In pl, this message translates to:
  /// **'Rola'**
  String get role;

  /// No description provided for @inviteSent.
  ///
  /// In pl, this message translates to:
  /// **'Zaproszenie wysłane'**
  String get inviteSent;

  /// No description provided for @inviteError.
  ///
  /// In pl, this message translates to:
  /// **'Błąd wysyłania zaproszenia'**
  String get inviteError;

  /// No description provided for @resendInvite.
  ///
  /// In pl, this message translates to:
  /// **'Wyślij ponownie'**
  String get resendInvite;

  /// No description provided for @deleteInvite.
  ///
  /// In pl, this message translates to:
  /// **'Usuń zaproszenie'**
  String get deleteInvite;

  /// No description provided for @deleteInviteConfirm.
  ///
  /// In pl, this message translates to:
  /// **'Czy na pewno chcesz usunąć to zaproszenie?'**
  String get deleteInviteConfirm;

  /// No description provided for @inviteDeleted.
  ///
  /// In pl, this message translates to:
  /// **'Zaproszenie usunięte'**
  String get inviteDeleted;

  /// No description provided for @invitePending.
  ///
  /// In pl, this message translates to:
  /// **'Oczekujące'**
  String get invitePending;

  /// No description provided for @inviteAccepted.
  ///
  /// In pl, this message translates to:
  /// **'Zaakceptowane'**
  String get inviteAccepted;

  /// No description provided for @inviteExpired.
  ///
  /// In pl, this message translates to:
  /// **'Wygasłe'**
  String get inviteExpired;

  /// No description provided for @noInvites.
  ///
  /// In pl, this message translates to:
  /// **'Brak zaproszeń'**
  String get noInvites;

  /// No description provided for @noInvitesDesc.
  ///
  /// In pl, this message translates to:
  /// **'Kliknij \'+\' aby wysłać pierwsze zaproszenie'**
  String get noInvitesDesc;

  /// No description provided for @leaveRequest.
  ///
  /// In pl, this message translates to:
  /// **'Wniosek urlopowy'**
  String get leaveRequest;

  /// No description provided for @leaveHours.
  ///
  /// In pl, this message translates to:
  /// **'Godziny urlopu'**
  String get leaveHours;

  /// No description provided for @leaveDate.
  ///
  /// In pl, this message translates to:
  /// **'Data urlopu'**
  String get leaveDate;

  /// No description provided for @remainingLeave.
  ///
  /// In pl, this message translates to:
  /// **'Pozostały urlop'**
  String get remainingLeave;

  /// No description provided for @addLeave.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj urlop'**
  String get addLeave;

  /// No description provided for @editLeave.
  ///
  /// In pl, this message translates to:
  /// **'Edytuj urlop'**
  String get editLeave;

  /// No description provided for @deleteLeave.
  ///
  /// In pl, this message translates to:
  /// **'Usuń urlop'**
  String get deleteLeave;

  /// No description provided for @deleteLeaveConfirm.
  ///
  /// In pl, this message translates to:
  /// **'Czy na pewno chcesz usunąć ten urlop?'**
  String get deleteLeaveConfirm;

  /// No description provided for @leaveAdded.
  ///
  /// In pl, this message translates to:
  /// **'Urlop dodany'**
  String get leaveAdded;

  /// No description provided for @leaveUpdated.
  ///
  /// In pl, this message translates to:
  /// **'Urlop zaktualizowany'**
  String get leaveUpdated;

  /// No description provided for @leaveDeleted.
  ///
  /// In pl, this message translates to:
  /// **'Urlop usunięty'**
  String get leaveDeleted;

  /// No description provided for @leaveError.
  ///
  /// In pl, this message translates to:
  /// **'Błąd operacji urlopu'**
  String get leaveError;

  /// No description provided for @noLeaves.
  ///
  /// In pl, this message translates to:
  /// **'Brak urlopów'**
  String get noLeaves;

  /// No description provided for @noLeavesDesc.
  ///
  /// In pl, this message translates to:
  /// **'Brak zarejestrowanych urlopów dla wybranego pracownika'**
  String get noLeavesDesc;

  /// No description provided for @hours.
  ///
  /// In pl, this message translates to:
  /// **'godzin'**
  String get hours;

  /// No description provided for @hour.
  ///
  /// In pl, this message translates to:
  /// **'godzina'**
  String get hour;

  /// No description provided for @holiday.
  ///
  /// In pl, this message translates to:
  /// **'Święto'**
  String get holiday;

  /// No description provided for @holidayName.
  ///
  /// In pl, this message translates to:
  /// **'Nazwa święta'**
  String get holidayName;

  /// No description provided for @holidayDate.
  ///
  /// In pl, this message translates to:
  /// **'Data święta'**
  String get holidayDate;

  /// No description provided for @fixedHoliday.
  ///
  /// In pl, this message translates to:
  /// **'Święto stałe'**
  String get fixedHoliday;

  /// No description provided for @variableHoliday.
  ///
  /// In pl, this message translates to:
  /// **'Święto ruchome'**
  String get variableHoliday;

  /// No description provided for @fixedHolidays.
  ///
  /// In pl, this message translates to:
  /// **'Święta stałe'**
  String get fixedHolidays;

  /// No description provided for @variableHolidays.
  ///
  /// In pl, this message translates to:
  /// **'Święta ruchome'**
  String get variableHolidays;

  /// No description provided for @addHoliday.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj święto'**
  String get addHoliday;

  /// No description provided for @editHoliday.
  ///
  /// In pl, this message translates to:
  /// **'Edytuj święto'**
  String get editHoliday;

  /// No description provided for @deleteHoliday.
  ///
  /// In pl, this message translates to:
  /// **'Usuń święto'**
  String get deleteHoliday;

  /// No description provided for @deleteHolidayConfirm.
  ///
  /// In pl, this message translates to:
  /// **'Czy na pewno chcesz usunąć to święto?'**
  String get deleteHolidayConfirm;

  /// No description provided for @holidayAdded.
  ///
  /// In pl, this message translates to:
  /// **'Święto dodane'**
  String get holidayAdded;

  /// No description provided for @holidayDeleted.
  ///
  /// In pl, this message translates to:
  /// **'Święto usunięte'**
  String get holidayDeleted;

  /// No description provided for @holidayError.
  ///
  /// In pl, this message translates to:
  /// **'Błąd operacji święta'**
  String get holidayError;

  /// No description provided for @noHolidays.
  ///
  /// In pl, this message translates to:
  /// **'Brak świąt'**
  String get noHolidays;

  /// No description provided for @selectYear.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz rok'**
  String get selectYear;

  /// No description provided for @adjustment.
  ///
  /// In pl, this message translates to:
  /// **'Korekta'**
  String get adjustment;

  /// No description provided for @adjustmentType.
  ///
  /// In pl, this message translates to:
  /// **'Typ korekty'**
  String get adjustmentType;

  /// No description provided for @adjustmentReason.
  ///
  /// In pl, this message translates to:
  /// **'Powód korekty'**
  String get adjustmentReason;

  /// No description provided for @adjustmentTime.
  ///
  /// In pl, this message translates to:
  /// **'Godzina'**
  String get adjustmentTime;

  /// No description provided for @workDay.
  ///
  /// In pl, this message translates to:
  /// **'Dzień roboczy'**
  String get workDay;

  /// No description provided for @freeDay.
  ///
  /// In pl, this message translates to:
  /// **'Wolne'**
  String get freeDay;

  /// No description provided for @earlyEnd.
  ///
  /// In pl, this message translates to:
  /// **'Wcześniejsze zakończenie'**
  String get earlyEnd;

  /// No description provided for @lateStart.
  ///
  /// In pl, this message translates to:
  /// **'Późniejszy początek'**
  String get lateStart;

  /// No description provided for @addAdjustment.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj korektę'**
  String get addAdjustment;

  /// No description provided for @editAdjustment.
  ///
  /// In pl, this message translates to:
  /// **'Edytuj korektę'**
  String get editAdjustment;

  /// No description provided for @deleteAdjustment.
  ///
  /// In pl, this message translates to:
  /// **'Usuń korektę'**
  String get deleteAdjustment;

  /// No description provided for @deleteAdjustmentConfirm.
  ///
  /// In pl, this message translates to:
  /// **'Czy na pewno chcesz usunąć tę korektę?'**
  String get deleteAdjustmentConfirm;

  /// No description provided for @adjustmentAdded.
  ///
  /// In pl, this message translates to:
  /// **'Korekta dodana'**
  String get adjustmentAdded;

  /// No description provided for @adjustmentUpdated.
  ///
  /// In pl, this message translates to:
  /// **'Korekta zaktualizowana'**
  String get adjustmentUpdated;

  /// No description provided for @adjustmentDeleted.
  ///
  /// In pl, this message translates to:
  /// **'Korekta usunięta'**
  String get adjustmentDeleted;

  /// No description provided for @adjustmentError.
  ///
  /// In pl, this message translates to:
  /// **'Błąd operacji korekty'**
  String get adjustmentError;

  /// No description provided for @noAdjustments.
  ///
  /// In pl, this message translates to:
  /// **'Brak korekt'**
  String get noAdjustments;

  /// No description provided for @selectMonth.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz miesiąc'**
  String get selectMonth;

  /// No description provided for @selectDate.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz datę'**
  String get selectDate;

  /// No description provided for @summary.
  ///
  /// In pl, this message translates to:
  /// **'Podsumowanie'**
  String get summary;

  /// No description provided for @systemSummary.
  ///
  /// In pl, this message translates to:
  /// **'Podsumowanie systemu'**
  String get systemSummary;

  /// No description provided for @totalHours.
  ///
  /// In pl, this message translates to:
  /// **'Łącznie godzin'**
  String get totalHours;

  /// No description provided for @requiredHours.
  ///
  /// In pl, this message translates to:
  /// **'Wymagane godziny'**
  String get requiredHours;

  /// No description provided for @workedHours.
  ///
  /// In pl, this message translates to:
  /// **'Przepracowane godziny'**
  String get workedHours;

  /// No description provided for @overtime.
  ///
  /// In pl, this message translates to:
  /// **'Nadgodziny'**
  String get overtime;

  /// No description provided for @missing.
  ///
  /// In pl, this message translates to:
  /// **'Brakujące'**
  String get missing;

  /// No description provided for @totalEmployees.
  ///
  /// In pl, this message translates to:
  /// **'Łącznie pracowników'**
  String get totalEmployees;

  /// No description provided for @activeCards.
  ///
  /// In pl, this message translates to:
  /// **'Aktywne karty'**
  String get activeCards;

  /// No description provided for @pendingInvites.
  ///
  /// In pl, this message translates to:
  /// **'Oczekujące zaproszenia'**
  String get pendingInvites;

  /// No description provided for @attendanceActivity.
  ///
  /// In pl, this message translates to:
  /// **'Aktywność obecności'**
  String get attendanceActivity;

  /// No description provided for @last7Days.
  ///
  /// In pl, this message translates to:
  /// **'Ostatnie 7 dni'**
  String get last7Days;

  /// No description provided for @checkIns.
  ///
  /// In pl, this message translates to:
  /// **'Wejścia'**
  String get checkIns;

  /// No description provided for @noChartData.
  ///
  /// In pl, this message translates to:
  /// **'Brak danych do wyświetlenia wykresu'**
  String get noChartData;

  /// No description provided for @today.
  ///
  /// In pl, this message translates to:
  /// **'Dziś'**
  String get today;

  /// No description provided for @thisMonth.
  ///
  /// In pl, this message translates to:
  /// **'Ten miesiąc'**
  String get thisMonth;

  /// No description provided for @thisYear.
  ///
  /// In pl, this message translates to:
  /// **'Ten rok'**
  String get thisYear;

  /// No description provided for @date.
  ///
  /// In pl, this message translates to:
  /// **'Data'**
  String get date;

  /// No description provided for @time.
  ///
  /// In pl, this message translates to:
  /// **'Czas'**
  String get time;

  /// No description provided for @type.
  ///
  /// In pl, this message translates to:
  /// **'Typ'**
  String get type;

  /// No description provided for @description.
  ///
  /// In pl, this message translates to:
  /// **'Opis'**
  String get description;

  /// No description provided for @details.
  ///
  /// In pl, this message translates to:
  /// **'Szczegóły'**
  String get details;

  /// No description provided for @january.
  ///
  /// In pl, this message translates to:
  /// **'Styczeń'**
  String get january;

  /// No description provided for @february.
  ///
  /// In pl, this message translates to:
  /// **'Luty'**
  String get february;

  /// No description provided for @march.
  ///
  /// In pl, this message translates to:
  /// **'Marzec'**
  String get march;

  /// No description provided for @april.
  ///
  /// In pl, this message translates to:
  /// **'Kwiecień'**
  String get april;

  /// No description provided for @may.
  ///
  /// In pl, this message translates to:
  /// **'Maj'**
  String get may;

  /// No description provided for @june.
  ///
  /// In pl, this message translates to:
  /// **'Czerwiec'**
  String get june;

  /// No description provided for @july.
  ///
  /// In pl, this message translates to:
  /// **'Lipiec'**
  String get july;

  /// No description provided for @august.
  ///
  /// In pl, this message translates to:
  /// **'Sierpień'**
  String get august;

  /// No description provided for @september.
  ///
  /// In pl, this message translates to:
  /// **'Wrzesień'**
  String get september;

  /// No description provided for @october.
  ///
  /// In pl, this message translates to:
  /// **'Październik'**
  String get october;

  /// No description provided for @november.
  ///
  /// In pl, this message translates to:
  /// **'Listopad'**
  String get november;

  /// No description provided for @december.
  ///
  /// In pl, this message translates to:
  /// **'Grudzień'**
  String get december;

  /// No description provided for @monday.
  ///
  /// In pl, this message translates to:
  /// **'Poniedziałek'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In pl, this message translates to:
  /// **'Wtorek'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In pl, this message translates to:
  /// **'Środa'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In pl, this message translates to:
  /// **'Czwartek'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In pl, this message translates to:
  /// **'Piątek'**
  String get friday;

  /// No description provided for @saturday.
  ///
  /// In pl, this message translates to:
  /// **'Sobota'**
  String get saturday;

  /// No description provided for @sunday.
  ///
  /// In pl, this message translates to:
  /// **'Niedziela'**
  String get sunday;

  /// No description provided for @mon.
  ///
  /// In pl, this message translates to:
  /// **'Pn'**
  String get mon;

  /// No description provided for @tue.
  ///
  /// In pl, this message translates to:
  /// **'Wt'**
  String get tue;

  /// No description provided for @wed.
  ///
  /// In pl, this message translates to:
  /// **'Śr'**
  String get wed;

  /// No description provided for @thu.
  ///
  /// In pl, this message translates to:
  /// **'Cz'**
  String get thu;

  /// No description provided for @fri.
  ///
  /// In pl, this message translates to:
  /// **'Pt'**
  String get fri;

  /// No description provided for @sat.
  ///
  /// In pl, this message translates to:
  /// **'Sb'**
  String get sat;

  /// No description provided for @sun.
  ///
  /// In pl, this message translates to:
  /// **'Nd'**
  String get sun;

  /// No description provided for @errorOccurred.
  ///
  /// In pl, this message translates to:
  /// **'Wystąpił błąd'**
  String get errorOccurred;

  /// No description provided for @tryAgain.
  ///
  /// In pl, this message translates to:
  /// **'Spróbuj ponownie'**
  String get tryAgain;

  /// No description provided for @noData.
  ///
  /// In pl, this message translates to:
  /// **'Brak danych'**
  String get noData;

  /// No description provided for @noResults.
  ///
  /// In pl, this message translates to:
  /// **'Brak wyników'**
  String get noResults;

  /// No description provided for @noEmployees.
  ///
  /// In pl, this message translates to:
  /// **'Brak pracowników'**
  String get noEmployees;

  /// No description provided for @noEmployeesDesc.
  ///
  /// In pl, this message translates to:
  /// **'Brak pracowników w systemie. Kliknij \'+\' aby dodać pierwszego pracownika.'**
  String get noEmployeesDesc;

  /// No description provided for @fieldRequired.
  ///
  /// In pl, this message translates to:
  /// **'Pole wymagane'**
  String get fieldRequired;

  /// No description provided for @minimumLength.
  ///
  /// In pl, this message translates to:
  /// **'Minimum {count} znaki'**
  String minimumLength(Object count);

  /// No description provided for @invalidEmail.
  ///
  /// In pl, this message translates to:
  /// **'Nieprawidłowy adres email'**
  String get invalidEmail;

  /// No description provided for @invalidCredentials.
  ///
  /// In pl, this message translates to:
  /// **'Nieprawidłowe dane logowania'**
  String get invalidCredentials;

  /// No description provided for @loginError.
  ///
  /// In pl, this message translates to:
  /// **'Błąd logowania'**
  String get loginError;

  /// No description provided for @loginSuccess.
  ///
  /// In pl, this message translates to:
  /// **'Zalogowano pomyślnie'**
  String get loginSuccess;

  /// No description provided for @superAdmin.
  ///
  /// In pl, this message translates to:
  /// **'Super Administrator'**
  String get superAdmin;

  /// No description provided for @owner.
  ///
  /// In pl, this message translates to:
  /// **'Właściciel'**
  String get owner;

  /// No description provided for @accountant.
  ///
  /// In pl, this message translates to:
  /// **'Księgowy'**
  String get accountant;

  /// No description provided for @manager.
  ///
  /// In pl, this message translates to:
  /// **'Kierownik'**
  String get manager;

  /// No description provided for @employee.
  ///
  /// In pl, this message translates to:
  /// **'Pracownik'**
  String get employee;

  /// No description provided for @unknownRole.
  ///
  /// In pl, this message translates to:
  /// **'Nieznana rola'**
  String get unknownRole;

  /// No description provided for @preferredWorkingHours.
  ///
  /// In pl, this message translates to:
  /// **'Preferowane godziny pracy'**
  String get preferredWorkingHours;

  /// No description provided for @dayOfWeek.
  ///
  /// In pl, this message translates to:
  /// **'Dzień tygodnia'**
  String get dayOfWeek;

  /// No description provided for @startTime.
  ///
  /// In pl, this message translates to:
  /// **'Godzina rozpoczęcia'**
  String get startTime;

  /// No description provided for @endTime.
  ///
  /// In pl, this message translates to:
  /// **'Godzina zakończenia'**
  String get endTime;

  /// No description provided for @breakTime.
  ///
  /// In pl, this message translates to:
  /// **'Przerwa'**
  String get breakTime;

  /// No description provided for @breakDuration.
  ///
  /// In pl, this message translates to:
  /// **'Czas przerwy'**
  String get breakDuration;

  /// No description provided for @breakMinutes.
  ///
  /// In pl, this message translates to:
  /// **'{minutes} min'**
  String breakMinutes(Object minutes);

  /// No description provided for @createEmploymentType.
  ///
  /// In pl, this message translates to:
  /// **'Utwórz typ zatrudnienia'**
  String get createEmploymentType;

  /// No description provided for @employmentTypeName.
  ///
  /// In pl, this message translates to:
  /// **'Nazwa typu zatrudnienia'**
  String get employmentTypeName;

  /// No description provided for @workingHoursPerDay.
  ///
  /// In pl, this message translates to:
  /// **'Godziny pracy dziennie'**
  String get workingHoursPerDay;

  /// No description provided for @breakTimeMinutes.
  ///
  /// In pl, this message translates to:
  /// **'Przerwa (minuty)'**
  String get breakTimeMinutes;

  /// No description provided for @employmentTypeCreated.
  ///
  /// In pl, this message translates to:
  /// **'Typ zatrudnienia utworzony'**
  String get employmentTypeCreated;

  /// No description provided for @employmentTypeError.
  ///
  /// In pl, this message translates to:
  /// **'Błąd tworzenia typu zatrudnienia'**
  String get employmentTypeError;

  /// No description provided for @noEmploymentTypes.
  ///
  /// In pl, this message translates to:
  /// **'Brak typów zatrudnienia'**
  String get noEmploymentTypes;

  /// No description provided for @noEmploymentTypesDesc.
  ///
  /// In pl, this message translates to:
  /// **'Kliknij \'+\' aby utworzyć pierwszy typ zatrudnienia'**
  String get noEmploymentTypesDesc;

  /// No description provided for @welcome.
  ///
  /// In pl, this message translates to:
  /// **'Witaj'**
  String get welcome;

  /// No description provided for @quickActions.
  ///
  /// In pl, this message translates to:
  /// **'Szybkie akcje'**
  String get quickActions;

  /// No description provided for @myLeaves.
  ///
  /// In pl, this message translates to:
  /// **'Moje urlopy'**
  String get myLeaves;

  /// No description provided for @manageLeaves.
  ///
  /// In pl, this message translates to:
  /// **'Zarządzanie urlopami'**
  String get manageLeaves;

  /// No description provided for @noUserData.
  ///
  /// In pl, this message translates to:
  /// **'Brak danych użytkownika'**
  String get noUserData;

  /// No description provided for @monthSummary.
  ///
  /// In pl, this message translates to:
  /// **'Podsumowanie miesiąca'**
  String get monthSummary;

  /// No description provided for @worked.
  ///
  /// In pl, this message translates to:
  /// **'Przepracowane'**
  String get worked;

  /// No description provided for @required.
  ///
  /// In pl, this message translates to:
  /// **'Wymagane'**
  String get required;

  /// No description provided for @deficit.
  ///
  /// In pl, this message translates to:
  /// **'Deficyt'**
  String get deficit;

  /// No description provided for @unregisteredCardReads.
  ///
  /// In pl, this message translates to:
  /// **'Nieprzypisane odczyty'**
  String get unregisteredCardReads;

  /// No description provided for @unregisteredCard.
  ///
  /// In pl, this message translates to:
  /// **'Nieprzypisana'**
  String get unregisteredCard;

  /// No description provided for @cardNotAssigned.
  ///
  /// In pl, this message translates to:
  /// **'Ta karta nie jest przypisana do żadnego pracownika'**
  String get cardNotAssigned;

  /// No description provided for @noUnregisteredReads.
  ///
  /// In pl, this message translates to:
  /// **'Brak nieprzypisanych odczytów'**
  String get noUnregisteredReads;

  /// No description provided for @allCardsAssigned.
  ///
  /// In pl, this message translates to:
  /// **'Wszystkie karty są poprawnie przypisane'**
  String get allCardsAssigned;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pl'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pl':
      return AppLocalizationsPl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
