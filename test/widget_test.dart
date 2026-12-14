import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sknk/core/models/user_model.dart';
import 'package:sknk/core/services/commission_service.dart';
import 'package:sknk/main.dart';
import 'package:sknk/providers/auth_provider.dart';
import 'package:sknk/providers/property_provider.dart';
import 'package:sknk/providers/viewing_provider.dart';
import 'package:sknk/ui/screens/auth/complete_owner_profile_screen.dart';
import 'package:sknk/ui/screens/auth/login_screen.dart';
import 'package:sknk/ui/screens/onboarding/onboarding_screen.dart';
import 'package:sknk/ui/screens/owner/owner_main_navigation.dart';
import 'package:sknk/ui/screens/splash/splash_screen.dart';
import 'package:sknk/ui/screens/student/student_home_screen.dart';
import 'package:sknk/ui/screens/student/student_main_navigation.dart';
import 'package:sknk/core/models/property_model.dart';
import 'package:sknk/ui/screens/student/property_details_screen.dart';
import 'package:sknk/ui/screens/admin/admin_dashboard_screen.dart';
import 'package:sknk/ui/screens/owner/add_property_screen.dart';
import 'package:sknk/ui/screens/owner/my_properties_screen.dart';
import 'package:sknk/ui/widgets/property_card.dart';

AuthProvider _authWithUser(UserModel? user) {
  final auth = AuthProvider();
  auth.setCurrentUserForTest(user);
  return auth;
}

UserModel _mockAdmin() => UserModel(
      uid: 'admin_1',
      email: 'noornady00@gmail.com',
      name: 'نور الدين نادي',
      role: 'admin',
      profileCompleted: true,
    );

UserModel _mockOwner() => UserModel(
      uid: 'owner_me',
      email: 'owner@sknk.app',
      name: 'أحمد المالك',
      phoneNumber: '01012345678',
      role: 'owner',
      profileCompleted: true,
    );

UserModel _mockStudent() => UserModel(
      uid: 'student_1',
      email: 'student@sknk.app',
      name: 'محمود الطالب',
      phoneNumber: '01099887766',
      role: 'student',
      profileCompleted: true,
      university: 'جامعة المنيا',
    );

void main() {
  testWidgets('Sknk smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SknkApp());
    expect(find.byType(SknkApp), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('OnboardingScreen renders with redesigned 3-step flow', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));

    // Verify CustomPaint background exists
    expect(find.byType(CustomPaint), findsWidgets);

    // Verify initial page title
    expect(find.text('بحث ذكي عن سكنك'), findsOneWidget);
    expect(find.text('التالي'), findsOneWidget);
    expect(find.text('تخطي'), findsOneWidget);

    // Tap next to go to page 2
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('حجز ومعاينة سهلة'), findsOneWidget);

    // Tap next to go to page 3
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('ضمان وأمان كامل'), findsOneWidget);
    expect(find.text('ابدأ الآن'), findsOneWidget);
  });

  testWidgets('LoginScreen renders with clean soft UI and Sknk logo', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => CommissionService()),
        ],
        child: const MaterialApp(home: LoginScreen()),
      ),
    );
    await tester.pump();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('تسجيل الدخول'), findsWidgets);
    expect(find.text('تصفح التطبيق كزائر'), findsOneWidget);
    expect(find.textContaining('بطاقة الشفافية'), findsNothing);
    expect(find.textContaining('عمولة المنصة'), findsNothing);
  });

  testWidgets(
    'SplashScreen renders with custom paint background and logo',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => AuthProvider()),
            ChangeNotifierProvider(create: (_) => PropertyProvider()),
          ],
          child: const MaterialApp(home: SplashScreen()),
        ),
      );
      await tester.pump();
      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
      await tester.pump(const Duration(seconds: 3));
    },
  );

  testWidgets(
    'StudentHomeScreen renders top header, search bar, and hero banner without overflow',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => AuthProvider()),
            ChangeNotifierProvider(create: (_) => PropertyProvider()),
          ],
          child: MaterialApp(
            locale: const Locale('ar', 'EG'),
            home: StudentHomeScreen(
              onOpenFavorites: () {},
              onOpenChat: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('سكنك'), findsWidgets);
      expect(find.textContaining('ابحث بالجامعة'), findsOneWidget);
      expect(find.textContaining('ابحث عن سكنك واطلب المعاينة'), findsOneWidget);
      expect(find.text('جامعة اللوتس'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('AdminDashboardScreen renders with Super Admin and sections', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => _authWithUser(_mockAdmin())),
          ChangeNotifierProvider(create: (_) => ViewingProvider()),
          ChangeNotifierProvider(create: (_) => CommissionService()),
          ChangeNotifierProvider(create: (_) => PropertyProvider()),
        ],
        child: const MaterialApp(
          locale: Locale('ar', 'EG'),
          home: AdminDashboardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('لوحة الإدارة العليا'), findsOneWidget);
    expect(find.text('Super Admin'), findsOneWidget);
    expect(find.text('noornady00@gmail.com'), findsOneWidget);
    expect(find.text('الإحصائيات والتحليلات الشاملة'), findsOneWidget);
    expect(find.textContaining('إدارة مستخدمي الطلبة'), findsOneWidget);
    expect(find.textContaining('إدارة الملاك والعقارات'), findsOneWidget);
    expect(find.textContaining('إدارة الشقق'), findsOneWidget);
    expect(find.textContaining('مراجعة الحجوزات'), findsOneWidget);
    expect(find.textContaining('إدارة المالية والعمولات'), findsOneWidget);
    expect(find.textContaining('إضافة مسؤول جديد'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('PropertyDetailsScreen opens BookingHousingScreen cleanly without freezing or overflow', (
    WidgetTester tester,
  ) async {
    final property = PropertyModel(
      id: 'test_p1',
      ownerId: 'owner_1',
      ownerName: 'أحمد محمد',
      ownerPhone: '01012345678',
      ownerWhatsapp: '01012345678',
      title: 'شقة طلابية مميزة قريبة من جامعة المنيا',
      description: 'شقة ممتازة وراقية',
      housingType: 'شقة',
      priceMonthly: 2500,
      governorate: 'المنيا',
      city: 'المنيا',
      district: 'حي شلبي',
      nearestUniversity: 'جامعة المنيا',
      amenities: ['واي فاي', 'مطبخ'],
      images: ['assets/images/minia_university.jpg'],
      rules: ['ممنوع التدخين'],
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => PropertyProvider()),
          ChangeNotifierProvider(create: (_) => ViewingProvider()),
        ],
        child: MaterialApp(
          locale: const Locale('ar', 'EG'),
          home: PropertyDetailsScreen(property: property),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify non-refund label, non-inclusive insurance label, and booking CTA
    expect(find.text('شهرياً غير شامل التأمين'), findsOneWidget);
    expect(find.textContaining('مسترد'), findsNothing);
    expect(find.text('طلب معاينة السكن'), findsOneWidget);

    // Tap the booking button to open BookingHousingScreen
    await tester.tap(find.text('طلب معاينة السكن'));
    await tester.pumpAndSettle();

    // Verify BookingHousingScreen renders completely (5% of 2500 = 125 ج.م)
    expect(find.text('حجز السكن وسداد العربون'), findsWidgets);
    expect(find.textContaining('125 ج.م'), findsOneWidget);
    expect(find.textContaining('01037864619'), findsOneWidget);
    expect(find.text('نسخ'), findsOneWidget);
    expect(find.textContaining('محفظة فودافون كاش'), findsOneWidget);
    expect(find.text('إرسال طلب الحجز للمراجعة'), findsOneWidget);

    // Tap submit without screenshot to verify validation doesn't freeze
    await tester.ensureVisible(find.text('إرسال طلب الحجز للمراجعة'));
    await tester.tap(find.text('إرسال طلب الحجز للمراجعة'));
    await tester.pump();
    expect(find.textContaining('إشعار تحويل فودافون كاش'), findsWidgets);

    // Tap back button to verify going back (pop) works cleanly
    await tester.tap(find.byIcon(Icons.arrow_forward_ios));
    await tester.pumpAndSettle();
    expect(find.byType(PropertyDetailsScreen), findsOneWidget);

    expect(tester.takeException(), isNull);
  });

  testWidgets('PropertyCard shows free badge and strikethrough percentage when Admin marks property free', (
    WidgetTester tester,
  ) async {
    final freeProp = PropertyModel(
      id: 'free_p1',
      ownerId: 'owner_1',
      ownerName: 'أحمد علي',
      ownerPhone: '01012345678',
      ownerWhatsapp: '01012345678',
      title: 'شقة مجانية للطلاب',
      description: 'مجهزة بالكامل',
      housingType: 'شقة كاملة',
      priceMonthly: 2000,
      ownerCommissionPercent: 12,
      studentCommissionPercent: 8,
      isOwnerFeeFree: true,
      isStudentFeeFree: true,
      ownerPaymentStatus: 'free',
      governorate: 'المنيا',
      city: 'المنيا',
      district: 'حي شلبي',
      nearestUniversity: 'جامعة المنيا',
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => PropertyProvider()),
          ChangeNotifierProvider(create: (_) => CommissionService()),
        ],
        child: MaterialApp(
          locale: const Locale('ar', 'EG'),
          home: Scaffold(
            body: SingleChildScrollView(
              child: PropertyCard(property: freeProp, onTap: () {}),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('رفع مجاناً'), findsWidgets);
    expect(find.text('8%'), findsOneWidget);
    final pctWidget = tester.widget<Text>(find.text('8%'));
    expect(pctWidget.style?.decoration, TextDecoration.lineThrough);
    // Owner percentage (12%) must not be exposed to students
    expect(find.textContaining('12%'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AddPropertyScreen shows only Owner percentage and not Student percentage', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => _authWithUser(_mockOwner())),
          ChangeNotifierProvider(create: (_) => PropertyProvider()),
          ChangeNotifierProvider(create: (_) => CommissionService()),
        ],
        child: const MaterialApp(
          locale: Locale('ar', 'EG'),
          home: AddPropertyScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('نسبة المنصة لإضافة الشقة'), findsOneWidget);
    expect(find.textContaining('10%'), findsWidgets);
    expect(find.textContaining('5%'), findsNothing);
    expect(find.text('دماريس'), findsOneWidget);
    expect(find.text('شلبي'), findsOneWidget);
    expect(find.text('عزبة شاهين'), findsOneWidget);
    expect(find.text('مكان آخر'), findsOneWidget);

    await tester.ensureVisible(find.text('مكان آخر'));
    await tester.tap(find.text('مكان آخر'));
    await tester.pumpAndSettle();
    expect(find.text('اكتب اسم المكان أو المنطقة *'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('CompleteOwnerProfileScreen uses updated UI and opens real photo picker sheet', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => _authWithUser(_mockOwner())),
        ],
        child: const MaterialApp(
          locale: Locale('ar', 'EG'),
          home: CompleteOwnerProfileScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('استكمال بيانات المالك'), findsOneWidget);
    expect(find.text('مرحباً بك شريكنا العزيز'), findsOneWidget);
    expect(find.text('المنيا'), findsWidgets);
    expect(find.text('المنيا الجديدة'), findsOneWidget);
    expect(find.text('دماريس'), findsOneWidget);

    await tester.tap(find.textContaining('إضافة صورة شخصية'));
    await tester.pumpAndSettle();

    expect(find.text('اختيار من المعرض'), findsOneWidget);
    expect(find.text('التقاط صورة بالكاميرا'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('MyPropertiesScreen renders paid and pending cards without overflow on narrow phones', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    SharedPreferences.setMockInitialValues({});
    final propProvider = PropertyProvider();
    await tester.runAsync(() async {
      await propProvider.addProperty(
        PropertyModel(
          id: 'paid_p1',
          ownerId: 'owner_me',
          ownerName: 'أحمد',
          ownerPhone: '01012345678',
          ownerWhatsapp: '01012345678',
          title: 'شقة دماريس مجهزة',
          description: 'وصف',
          housingType: 'شقة كاملة',
          priceMonthly: 800,
          ownerPaymentStatus: 'paid',
          ownerFeeAmount: 80,
          ownerTransferScreenshotUrl: 'https://example.com/receipt.jpg',
          governorate: 'المنيا',
          city: 'دماريس',
          district: 'دماريس',
          nearestUniversity: 'جامعة المنيا',
          status: 'active',
        ),
      );
      await propProvider.addProperty(
        PropertyModel(
          id: 'pend_p1',
          ownerId: 'owner_me',
          ownerName: 'أحمد',
          ownerPhone: '01012345678',
          ownerWhatsapp: '01012345678',
          title: 'شقة تحت المراجعة',
          description: 'وصف',
          housingType: 'شقة كاملة',
          priceMonthly: 1200,
          ownerPaymentStatus: 'pending_payment',
          ownerFeeAmount: 120,
          governorate: 'المنيا',
          city: 'شلبي',
          district: 'شلبي',
          nearestUniversity: 'جامعة اللوتس',
          status: 'pending',
        ),
      );
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => _authWithUser(_mockOwner())),
          ChangeNotifierProvider.value(value: propProvider),
          ChangeNotifierProvider(create: (_) => CommissionService()),
        ],
        child: const MaterialApp(
          locale: Locale('ar', 'EG'),
          home: MyPropertiesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('عرض الإسكرين'), findsOneWidget);
    expect(find.text('تحت المراجعة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('RBAC: Student is blocked from AdminDashboardScreen and OwnerMainNavigation', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => _authWithUser(_mockStudent())),
          ChangeNotifierProvider(create: (_) => PropertyProvider()),
          ChangeNotifierProvider(create: (_) => ViewingProvider()),
          ChangeNotifierProvider(create: (_) => CommissionService()),
        ],
        child: const MaterialApp(
          locale: Locale('ar', 'EG'),
          home: AdminDashboardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('لوحة الإدارة العليا'), findsNothing);
    expect(find.byType(StudentMainNavigation), findsOneWidget);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => _authWithUser(_mockStudent())),
          ChangeNotifierProvider(create: (_) => PropertyProvider()),
          ChangeNotifierProvider(create: (_) => ViewingProvider()),
          ChangeNotifierProvider(create: (_) => CommissionService()),
        ],
        child: const MaterialApp(
          locale: Locale('ar', 'EG'),
          home: OwnerMainNavigation(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('وحداتي السكنية المعروضة'), findsNothing);
    expect(find.byType(StudentMainNavigation), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('RBAC: Owner is blocked from AdminDashboardScreen and StudentMainNavigation, and cannot book on PropertyDetailsScreen', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => _authWithUser(_mockOwner())),
          ChangeNotifierProvider(create: (_) => PropertyProvider()),
          ChangeNotifierProvider(create: (_) => ViewingProvider()),
          ChangeNotifierProvider(create: (_) => CommissionService()),
        ],
        child: const MaterialApp(
          locale: Locale('ar', 'EG'),
          home: StudentMainNavigation(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(OwnerMainNavigation), findsOneWidget);

    final property = PropertyModel(
      id: 'owner_prop_1',
      ownerId: 'owner_me',
      ownerName: 'أحمد المالك',
      ownerPhone: '01012345678',
      ownerWhatsapp: '01012345678',
      title: 'شقة دماريس للمعاينة',
      description: 'وصف',
      housingType: 'شقة كاملة',
      priceMonthly: 2000,
      governorate: 'المنيا',
      city: 'دماريس',
      district: 'دماريس',
      nearestUniversity: 'جامعة المنيا',
      status: 'active',
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => _authWithUser(_mockOwner())),
          ChangeNotifierProvider(create: (_) => PropertyProvider()),
          ChangeNotifierProvider(create: (_) => CommissionService()),
        ],
        child: MaterialApp(
          locale: const Locale('ar', 'EG'),
          home: PropertyDetailsScreen(property: property),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('طلب معاينة السكن'), findsNothing);
    expect(find.text('معاينة للمالك — الحجز للطلاب فقط'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('RBAC: Guest is blocked from AdminDashboardScreen and redirected to LoginScreen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => PropertyProvider()),
          ChangeNotifierProvider(create: (_) => ViewingProvider()),
          ChangeNotifierProvider(create: (_) => CommissionService()),
        ],
        child: const MaterialApp(
          locale: Locale('ar', 'EG'),
          home: AdminDashboardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('لوحة الإدارة العليا'), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('Backend Auth: completeOwnerProfile preserves isVerified=false and blocks role switching', () async {
    SharedPreferences.setMockInitialValues({});
    final ownerAuth = _authWithUser(_mockOwner());
    final ownerOk = await ownerAuth.completeOwnerProfile(
      name: 'أحمد المالك',
      phoneNumber: '01012345678',
      whatsappNumber: '01012345678',
      city: 'المنيا - دماريس',
      ownerType: 'مالك أصلي للوحدة',
    );
    expect(ownerOk, isTrue);
    expect(ownerAuth.currentUser?.isVerified, isFalse);

    // Owner cannot switch to student
    final switchedToStudent = await ownerAuth.completeStudentProfile(
      name: 'أحمد',
      phoneNumber: '01012345678',
      whatsappNumber: '01012345678',
      governorate: 'المنيا',
      center: 'المنيا',
      university: 'جامعة المنيا',
      faculty: 'حاسبات',
    );
    expect(switchedToStudent, isFalse);

    // Student cannot switch to owner
    final studentAuth = _authWithUser(_mockStudent());
    final switchedToOwner = await studentAuth.completeOwnerProfile(
      name: 'محمود',
      phoneNumber: '01099887766',
      whatsappNumber: '01099887766',
      city: 'المنيا - دماريس',
      ownerType: 'مالك أصلي للوحدة',
    );
    expect(switchedToOwner, isFalse);
  });
}
