// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'RCP System';

  @override
  String get login => 'Sign In';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get loginButton => 'Login';

  @override
  String get logout => 'Logout';

  @override
  String get logoutConfirm => 'Are you sure you want to logout?';

  @override
  String get cancel => 'Cancel';

  @override
  String get ok => 'OK';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get add => 'Add';

  @override
  String get close => 'Close';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get loading => 'Loading...';

  @override
  String get error => 'Error';

  @override
  String get success => 'Success';

  @override
  String get search => 'Search';

  @override
  String get filter => 'Filter';

  @override
  String get refresh => 'Refresh';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get previous => 'Previous';

  @override
  String get submit => 'Submit';

  @override
  String get confirm => 'Confirm';

  @override
  String get reset => 'Reset';

  @override
  String get clear => 'Clear';

  @override
  String get apply => 'Apply';

  @override
  String get home => 'Home';

  @override
  String get profile => 'My Profile';

  @override
  String get settings => 'Settings';

  @override
  String get employees => 'Employees';

  @override
  String get attendance => 'Attendance';

  @override
  String get leaves => 'Leaves';

  @override
  String get cards => 'RFID Cards';

  @override
  String get invites => 'Invitations';

  @override
  String get statistics => 'Statistics';

  @override
  String get employmentTypes => 'Employment Types';

  @override
  String get holidays => 'Holiday Calendar';

  @override
  String get workdayAdjustments => 'Workday Adjustments';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get language => 'Language';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLightDesc => 'Always light theme';

  @override
  String get themeDarkDesc => 'Always dark theme';

  @override
  String get themeSystemDesc => 'Automatically match system';

  @override
  String get polish => 'Polski';

  @override
  String get english => 'English';

  @override
  String get aboutApp => 'About App';

  @override
  String get appVersion => 'App Version';

  @override
  String get appDescription => 'RCP - Time Tracking';

  @override
  String get appSubtitle => 'Work Time Management System';

  @override
  String get myAttendance => 'My Attendance';

  @override
  String get monthlyReport => 'Monthly Report';

  @override
  String get employeeList => 'Employee List';

  @override
  String get employeeDetails => 'Employee Details';

  @override
  String get addEmployee => 'Add Employee';

  @override
  String get editEmployee => 'Edit Employee';

  @override
  String get deleteEmployee => 'Delete Employee';

  @override
  String get deleteEmployeeConfirm =>
      'Are you sure you want to delete this employee?';

  @override
  String get firstName => 'First Name';

  @override
  String get lastName => 'Last Name';

  @override
  String get middleName => 'Middle Name';

  @override
  String get fullName => 'Full Name';

  @override
  String get accountInfo => 'Account Information';

  @override
  String get employeeInfo => 'Employee Data';

  @override
  String get currentEmployment => 'Current Employment';

  @override
  String get employmentHistory => 'Employment History';

  @override
  String get username => 'Username';

  @override
  String get displayName => 'Display Name';

  @override
  String get createdAt => 'Created At';

  @override
  String get status => 'Status';

  @override
  String get active => 'Active';

  @override
  String get inactive => 'Inactive';

  @override
  String get activeEmployment => 'ACTIVE';

  @override
  String get actions => 'Actions';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get changePassword => 'Change Password';

  @override
  String get oldPassword => 'Old Password';

  @override
  String get newPassword => 'New Password';

  @override
  String get confirmPassword => 'Confirm New Password';

  @override
  String get passwordMinLength => 'Password must be at least 6 characters';

  @override
  String get passwordsNotMatch => 'New passwords do not match';

  @override
  String get passwordChanged => 'Password changed successfully';

  @override
  String get profileUpdated => 'Profile updated';

  @override
  String get updateError => 'Update error';

  @override
  String get employmentType => 'Employment Type';

  @override
  String get workingHours => 'Working Hours';

  @override
  String get hoursPerDay => ' hours/day';

  @override
  String get startDate => 'Start Date';

  @override
  String get endDate => 'End Date';

  @override
  String get endDateOptional => 'End Date (optional)';

  @override
  String get undetermined => 'Undetermined';

  @override
  String get assignEmployment => 'Assign Employment';

  @override
  String get employmentAssigned => 'Employment assigned';

  @override
  String get employmentAssignError => 'Employment assignment error';

  @override
  String get assignCard => 'Assign Card';

  @override
  String get cardNumber => 'Card Number';

  @override
  String get cardKey => 'Card Key';

  @override
  String get selectEmployee => 'Select Employee';

  @override
  String get cardAssigned => 'Card assigned!';

  @override
  String get cardAssignError => 'Card assignment error';

  @override
  String get cardInfo => 'RFID Card Information';

  @override
  String get cardInfoDesc =>
      '• Each employee can have multiple cards\\n• Cards are used for time tracking\\n• Card number must be unique in the system';

  @override
  String get cardNumberTooShort => 'Card number too short';

  @override
  String get enterCardNumber => 'Enter card number';

  @override
  String get cardNumberHint => 'e.g. CARD-001 or RFID code';

  @override
  String get uniqueCardId => 'Unique RFID card identifier';

  @override
  String get numberOfCards => 'Number of cards';

  @override
  String get sendInvite => 'Send Invitation';

  @override
  String get inviteEmail => 'Invitation Email';

  @override
  String get role => 'Role';

  @override
  String get inviteSent => 'Invitation sent';

  @override
  String get inviteError => 'Invitation error';

  @override
  String get resendInvite => 'Resend';

  @override
  String get deleteInvite => 'Delete Invitation';

  @override
  String get deleteInviteConfirm =>
      'Are you sure you want to delete this invitation?';

  @override
  String get inviteDeleted => 'Invitation deleted';

  @override
  String get invitePending => 'Pending';

  @override
  String get inviteAccepted => 'Accepted';

  @override
  String get inviteExpired => 'Expired';

  @override
  String get noInvites => 'No Invitations';

  @override
  String get noInvitesDesc => 'Click \'+\' to send your first invitation';

  @override
  String get leaveRequest => 'Leave Request';

  @override
  String get leaveHours => 'Leave Hours';

  @override
  String get leaveDate => 'Leave Date';

  @override
  String get remainingLeave => 'Remaining Leave';

  @override
  String get addLeave => 'Add Leave';

  @override
  String get editLeave => 'Edit Leave';

  @override
  String get deleteLeave => 'Delete Leave';

  @override
  String get deleteLeaveConfirm =>
      'Are you sure you want to delete this leave?';

  @override
  String get leaveAdded => 'Leave added';

  @override
  String get leaveUpdated => 'Leave updated';

  @override
  String get leaveDeleted => 'Leave deleted';

  @override
  String get leaveError => 'Leave operation error';

  @override
  String get noLeaves => 'No Leaves';

  @override
  String get noLeavesDesc => 'No leaves registered for the selected employee';

  @override
  String get hours => 'hours';

  @override
  String get hour => ' hour';

  @override
  String get holiday => 'Holiday';

  @override
  String get holidayName => 'Holiday Name';

  @override
  String get holidayDate => 'Holiday Date';

  @override
  String get fixedHoliday => 'Fixed Holiday';

  @override
  String get variableHoliday => 'Variable Holiday';

  @override
  String get fixedHolidays => 'Fixed Holidays';

  @override
  String get variableHolidays => 'Variable Holidays';

  @override
  String get addHoliday => 'Add Holiday';

  @override
  String get editHoliday => 'Edit Holiday';

  @override
  String get deleteHoliday => 'Delete Holiday';

  @override
  String get deleteHolidayConfirm =>
      'Are you sure you want to delete this holiday?';

  @override
  String get holidayAdded => 'Holiday added';

  @override
  String get holidayDeleted => 'Holiday deleted';

  @override
  String get holidayError => 'Holiday operation error';

  @override
  String get noHolidays => 'No Holidays';

  @override
  String get selectYear => 'Select Year';

  @override
  String get adjustment => 'Adjustment';

  @override
  String get adjustmentType => 'Adjustment Type';

  @override
  String get adjustmentReason => 'Adjustment Reason';

  @override
  String get adjustmentTime => 'Time';

  @override
  String get workDay => 'Work Day';

  @override
  String get freeDay => 'Free Day';

  @override
  String get earlyEnd => 'Early End';

  @override
  String get lateStart => 'Late Start';

  @override
  String get addAdjustment => 'Add Adjustment';

  @override
  String get editAdjustment => 'Edit Adjustment';

  @override
  String get deleteAdjustment => 'Delete Adjustment';

  @override
  String get deleteAdjustmentConfirm =>
      'Are you sure you want to delete this adjustment?';

  @override
  String get adjustmentAdded => 'Adjustment added';

  @override
  String get adjustmentUpdated => 'Adjustment updated';

  @override
  String get adjustmentDeleted => 'Adjustment deleted';

  @override
  String get adjustmentError => 'Adjustment operation error';

  @override
  String get noAdjustments => 'No Adjustments';

  @override
  String get selectMonth => 'Select Month';

  @override
  String get selectDate => 'Select Date';

  @override
  String get summary => 'Summary';

  @override
  String get systemSummary => 'System Summary';

  @override
  String get totalHours => 'Total Hours';

  @override
  String get requiredHours => 'Required Hours';

  @override
  String get workedHours => 'Worked Hours';

  @override
  String get overtime => 'Overtime';

  @override
  String get missing => 'Missing';

  @override
  String get totalEmployees => 'Total Employees';

  @override
  String get activeCards => 'Active Cards';

  @override
  String get pendingInvites => 'Pending Invitations';

  @override
  String get attendanceActivity => 'Attendance Activity';

  @override
  String get last7Days => 'Last 7 Days';

  @override
  String get checkIns => 'Check-ins';

  @override
  String get noChartData => 'No chart data available';

  @override
  String get today => 'Today';

  @override
  String get thisMonth => 'This Month';

  @override
  String get thisYear => 'This Year';

  @override
  String get date => 'Date';

  @override
  String get time => 'Time';

  @override
  String get type => 'Type';

  @override
  String get description => 'Description';

  @override
  String get details => 'Details';

  @override
  String get january => 'January';

  @override
  String get february => 'February';

  @override
  String get march => 'March';

  @override
  String get april => 'April';

  @override
  String get may => 'May';

  @override
  String get june => 'June';

  @override
  String get july => 'July';

  @override
  String get august => 'August';

  @override
  String get september => 'September';

  @override
  String get october => 'October';

  @override
  String get november => 'November';

  @override
  String get december => 'December';

  @override
  String get monday => 'Monday';

  @override
  String get tuesday => 'Tuesday';

  @override
  String get wednesday => 'Wednesday';

  @override
  String get thursday => 'Thursday';

  @override
  String get friday => 'Friday';

  @override
  String get saturday => 'Saturday';

  @override
  String get sunday => 'Sunday';

  @override
  String get mon => 'Mon';

  @override
  String get tue => 'Tue';

  @override
  String get wed => 'Wed';

  @override
  String get thu => 'Thu';

  @override
  String get fri => 'Fri';

  @override
  String get sat => 'Sat';

  @override
  String get sun => 'Sun';

  @override
  String get errorOccurred => 'An error occurred';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get noData => 'No Data';

  @override
  String get noResults => 'No Results';

  @override
  String get noEmployees => 'No Employees';

  @override
  String get noEmployeesDesc =>
      'No employees in the system. Click \'+\' to add the first employee.';

  @override
  String get fieldRequired => 'Field required';

  @override
  String minimumLength(Object count) {
    return 'Minimum $count characters';
  }

  @override
  String get invalidEmail => 'Invalid email address';

  @override
  String get invalidCredentials => 'Invalid credentials';

  @override
  String get loginError => 'Login error';

  @override
  String get loginSuccess => 'Logged in successfully';

  @override
  String get superAdmin => 'Super Administrator';

  @override
  String get owner => 'Owner';

  @override
  String get accountant => 'Accountant';

  @override
  String get manager => 'Manager';

  @override
  String get employee => 'Employee';

  @override
  String get unknownRole => 'Unknown Role';

  @override
  String get preferredWorkingHours => 'Preferred Working Hours';

  @override
  String get dayOfWeek => 'Day of Week';

  @override
  String get startTime => 'Start Time';

  @override
  String get endTime => 'End Time';

  @override
  String get breakTime => 'Break Time';

  @override
  String get breakDuration => 'Break Duration';

  @override
  String breakMinutes(Object minutes) {
    return '$minutes min';
  }

  @override
  String get createEmploymentType => 'Create Employment Type';

  @override
  String get employmentTypeName => 'Employment Type Name';

  @override
  String get workingHoursPerDay => 'Working Hours Per Day';

  @override
  String get breakTimeMinutes => 'Break Time (minutes)';

  @override
  String get employmentTypeCreated => 'Employment type created';

  @override
  String get employmentTypeError => 'Employment type error';

  @override
  String get noEmploymentTypes => 'No Employment Types';

  @override
  String get noEmploymentTypesDesc =>
      'Click \'+\' to create the first employment type';

  @override
  String get welcome => 'Welcome';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get myLeaves => 'My Leaves';

  @override
  String get manageLeaves => 'Manage Leaves';

  @override
  String get noUserData => 'No user data';

  @override
  String get monthSummary => 'Month Summary';

  @override
  String get worked => 'Worked';

  @override
  String get required => 'Required';

  @override
  String get deficit => 'Deficit';

  @override
  String get unregisteredCardReads => 'Unregistered Card Reads';

  @override
  String get unregisteredCard => 'Unregistered';

  @override
  String get cardNotAssigned => 'This card is not assigned to any employee';

  @override
  String get noUnregisteredReads => 'No unregistered reads';

  @override
  String get allCardsAssigned => 'All cards are properly assigned';
}
