import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const String kStoreWhatsApp = '967773542908';
const String kAdminPin = '773331';

// الألوان: أبيض وكريمي فاخر مع لمسات ذهبية دافئة
const Color kBgCream = Color(0xFFFAF6F0);
const Color kSurfaceWhite = Color(0xFFFFFFFF);
const Color kSoftCream = Color(0xFFF3ECE1);
const Color kAccentGold = Color(0xFFB58E46);
const Color kAccentGoldLight = Color(0xFFE6D5B8);
const Color kTextDark = Color(0xFF2B241E);
const Color kTextMuted = Color(0xFF7A6F63);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LuxuryGiftsApp());
}

class LuxuryGiftsApp extends StatelessWidget {
  const LuxuryGiftsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'هدايا الفخامة',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: kBgCream,
        primaryColor: kAccentGold,
        colorScheme: const ColorScheme.light(
          primary: kAccentGold,
          secondary: kSoftCream,
          surface: kSurfaceWhite,
          onPrimary: Colors.white,
          onSurface: kTextDark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: kSurfaceWhite,
          foregroundColor: kTextDark,
          elevation: 0,
          centerTitle: true,
          surfaceTintColor: Colors.transparent,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: kSurfaceWhite,
          hintStyle: const TextStyle(color: kTextMuted),
          labelStyle: const TextStyle(color: kTextMuted),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: kAccentGoldLight),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: kAccentGoldLight),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: kAccentGold, width: 1.5),
          ),
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: HomeShell(),
      ),
    );
  }
}

class GiftItem {
  final String id;
  final String title;
  final String price;
  final String category;
  final String imagePath;
  final bool isAsset;
  final bool isNew;

  GiftItem({
    required this.id,
    required this.title,
    required this.price,
    required this.category,
    required this.imagePath,
    this.isAsset = false,
    this.isNew = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'price': price,
        'category': category,
        'imagePath': imagePath,
        'isAsset': isAsset,
        'isNew': isNew,
      };

  factory GiftItem.fromJson(Map<String, dynamic> json) => GiftItem(
        id: json['id'] as String,
        title: json['title'] as String,
        price: json['price'] as String,
        category: json['category'] as String,
        imagePath: json['imagePath'] as String,
        isAsset: (json['isAsset'] as bool?) ?? false,
        isNew: (json['isNew'] as bool?) ?? false,
      );
}

class GiftOrder {
  final String orderCode;
  final String createdAt;
  final String customerName;
  final String customerPhone;
  final String recipientName;
  final String recipientPhone;
  final String address;
  final String notes;
  final String? selectedGiftTitle;
  final String? selectedGiftImagePath;
  final bool selectedGiftIsAsset;
  final String? customImagePath;
  String status;

  GiftOrder({
    required this.orderCode,
    required this.createdAt,
    required this.customerName,
    required this.customerPhone,
    required this.recipientName,
    required this.recipientPhone,
    required this.address,
    required this.notes,
    this.selectedGiftTitle,
    this.selectedGiftImagePath,
    this.selectedGiftIsAsset = false,
    this.customImagePath,
    this.status = 'قيد المراجعة',
  });

  Map<String, dynamic> toJson() => {
        'orderCode': orderCode,
        'createdAt': createdAt,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'recipientName': recipientName,
        'recipientPhone': recipientPhone,
        'address': address,
        'notes': notes,
        'selectedGiftTitle': selectedGiftTitle,
        'selectedGiftImagePath': selectedGiftImagePath,
        'selectedGiftIsAsset': selectedGiftIsAsset,
        'customImagePath': customImagePath,
        'status': status,
      };

  factory GiftOrder.fromJson(Map<String, dynamic> json) => GiftOrder(
        orderCode: json['orderCode'] as String,
        createdAt: json['createdAt'] as String,
        customerName: json['customerName'] as String,
        customerPhone: json['customerPhone'] as String,
        recipientName: json['recipientName'] as String,
        recipientPhone: json['recipientPhone'] as String,
        address: json['address'] as String,
        notes: (json['notes'] as String?) ?? '',
        selectedGiftTitle: json['selectedGiftTitle'] as String?,
        selectedGiftImagePath: json['selectedGiftImagePath'] as String?,
        selectedGiftIsAsset: (json['selectedGiftIsAsset'] as bool?) ?? false,
        customImagePath: json['customImagePath'] as String?,
        status: (json['status'] as String?) ?? 'قيد المراجعة',
      );
}

List<GiftItem> getDefaultGifts() {
  return [
    GiftItem(id: 'a01', title: 'بوكس ورد أحمر وشوكولاتة ودبدوب', price: 'حسب الطلب', category: 'بوكسات هدايا', imagePath: 'assets/images/gift_01.png', isAsset: true, isNew: true),
    GiftItem(id: 'a02', title: 'باقة مميزة مع شوكولاتة وورد', price: 'حسب الطلب', category: 'باقات ورد', imagePath: 'assets/images/gift_02.png', isAsset: true, isNew: false),
    GiftItem(id: 'a03', title: 'بوكس قلب برينجلز وشوكولاتة وورد', price: 'حسب الطلب', category: 'بوكسات شوكولاتة', imagePath: 'assets/images/gift_03.png', isAsset: true, isNew: true),
    GiftItem(id: 'a04', title: 'تنسيق شوكولاتة فاخر مع ورد أحمر', price: 'حسب الطلب', category: 'بوكسات شوكولاتة', imagePath: 'assets/images/gift_04.png', isAsset: true, isNew: false),
    GiftItem(id: 'a05', title: 'باقة وردية مع شوكولاتة Crave', price: 'حسب الطلب', category: 'باقات ورد', imagePath: 'assets/images/gift_05.png', isAsset: true, isNew: true),
    GiftItem(id: 'a06', title: 'باقة Crave وردية فاخرة', price: 'حسب الطلب', category: 'باقات ورد', imagePath: 'assets/images/gift_06.png', isAsset: true, isNew: false),
    GiftItem(id: 'a07', title: 'باقة سوداء وذهبية بالشوكولاتة', price: 'حسب الطلب', category: 'باقات شوكولاتة', imagePath: 'assets/images/gift_07.png', isAsset: true, isNew: false),
    GiftItem(id: 'a08', title: 'باقة قلب فيريرو مع حقيبة ساعة وورد', price: 'حسب الطلب', category: 'هدايا فاخرة', imagePath: 'assets/images/gift_08.png', isAsset: true, isNew: true),
    GiftItem(id: 'a09', title: 'باقة دبدوب LOVE مع ورد أبيض', price: 'حسب الطلب', category: 'دباديب وهدايا', imagePath: 'assets/images/gift_09.png', isAsset: true, isNew: false),
    GiftItem(id: 'a10', title: 'تنسيق كيندر وبوينو مع ورد وردي', price: 'حسب الطلب', category: 'بوكسات شوكولاتة', imagePath: 'assets/images/gift_10.png', isAsset: true, isNew: false),
    GiftItem(id: 'a11', title: 'باقة شوكولاتة ودبدوب أحمر كبير', price: 'حسب الطلب', category: 'بوكسات هدايا', imagePath: 'assets/images/gift_11.png', isAsset: true, isNew: true),
    GiftItem(id: 'a12', title: 'تنسيق باونتي وكيندر وورد أزرق', price: 'حسب الطلب', category: 'بوكسات شوكولاتة', imagePath: 'assets/images/gift_12.png', isAsset: true, isNew: false),
    GiftItem(id: 'a13', title: 'باقة ورد أحمر وأصفر بتغليف أنيق', price: 'حسب الطلب', category: 'باقات ورد', imagePath: 'assets/images/gift_13.png', isAsset: true, isNew: true),
    GiftItem(id: 'a14', title: 'بوكس قلب بالورد والشوكولاتة والمبالغ النقدية', price: 'حسب الطلب', category: 'هدايا فاخرة', imagePath: 'assets/images/gift_14.png', isAsset: true, isNew: true),
    GiftItem(id: 'a15', title: 'بوكس هدية حبيبتي مع دمية وشوكولاتة', price: 'حسب الطلب', category: 'بوكسات هدايا', imagePath: 'assets/images/gift_15.png', isAsset: true, isNew: false),
    GiftItem(id: 'a16', title: 'تنسيق الماجد للعود مع باقة ورد أحمر', price: 'حسب الطلب', category: 'عطور وهدايا', imagePath: 'assets/images/gift_16.png', isAsset: true, isNew: true),
    GiftItem(id: 'a17', title: 'بوكس دائري وردي مع عطر وورد أحمر', price: 'حسب الطلب', category: 'عطور وهدايا', imagePath: 'assets/images/gift_17.png', isAsset: true, isNew: false),
    GiftItem(id: 'a18', title: 'عطر أميرة العرب مع باقة ورد عنابي', price: 'حسب الطلب', category: 'عطور وهدايا', imagePath: 'assets/images/gift_18.png', isAsset: true, isNew: true),
    GiftItem(id: 'a19', title: 'عطر Nude Coral Diamond فاخر', price: 'حسب الطلب', category: 'عطور وهدايا', imagePath: 'assets/images/gift_19.png', isAsset: true, isNew: false),
    GiftItem(id: 'a20', title: 'عطر إبراهيم القرشي Grey Pearl Diamond', price: 'حسب الطلب', category: 'عطور وهدايا', imagePath: 'assets/images/gift_20.png', isAsset: true, isNew: true),
    GiftItem(id: 'a21', title: 'مجموعة عطور إبرااق مع ورد طبيعي', price: 'حسب الطلب', category: 'عطور وهدايا', imagePath: 'assets/images/gift_21.png', isAsset: true, isNew: true),
  ];
}

class LocalStore {
  static const _giftsKey = 'gifts_v2';
  static const _ordersKey = 'orders_v2';
  static const _seededKey = 'gifts_seeded_v2';

  static Future<List<GiftItem>> loadGifts() async {
    final prefs = await SharedPreferences.getInstance();
    final seeded = prefs.getBool(_seededKey) ?? false;
    final raw = prefs.getString(_giftsKey);

    if (!seeded || raw == null || raw.isEmpty) {
      final defaults = getDefaultGifts();
      await saveGifts(defaults);
      await prefs.setBool(_seededKey, true);
      return defaults;
    }

    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => GiftItem.fromJson(e as Map<String, dynamic>))
        .where((g) => g.isAsset || File(g.imagePath).existsSync())
        .toList();
  }

  static Future<void> saveGifts(List<GiftItem> gifts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _giftsKey,
      jsonEncode(gifts.map((e) => e.toJson()).toList()),
    );
  }

  static Future<List<GiftOrder>> loadOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_ordersKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => GiftOrder.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<void> saveOrders(List<GiftOrder> orders) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _ordersKey,
      jsonEncode(orders.map((e) => e.toJson()).toList()),
    );
  }

  static Future<String> persistImage(File source, String prefix) async {
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory('${dir.path}/gift_media');
    if (!folder.existsSync()) folder.createSync(recursive: true);
    final ext = source.path.split('.').last.toLowerCase();
    final safeExt = (ext.length <= 4 && ext.isNotEmpty) ? ext : 'jpg';
    final name = '${prefix}_${DateTime.now().millisecondsSinceEpoch}.$safeExt';
    final target = File('${folder.path}/$name');
    await source.copy(target.path);
    return target.path;
  }

  static Future<File> assetToTempFile(String assetPath, String name) async {
    final byteData = await rootBundle.load(assetPath);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$name.png');
    await file.writeAsBytes(
      byteData.buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes),
    );
    return file;
  }
}

Widget buildGiftImage(String path, {required bool isAsset, BoxFit fit = BoxFit.cover, double? width, double? height}) {
  if (isAsset) {
    return Image.asset(
      path,
      fit: fit,
      width: width,
      height: height,
      errorBuilder: (_, __, ___) => Container(
        color: kSoftCream,
        child: const Icon(Icons.broken_image_outlined, color: kAccentGold),
      ),
    );
  }
  return Image.file(
    File(path),
    fit: fit,
    width: width,
    height: height,
    errorBuilder: (_, __, ___) => Container(
      color: kSoftCream,
      child: const Icon(Icons.broken_image_outlined, color: kAccentGold),
    ),
  );
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tabIndex = 0;
  List<GiftItem> _gifts = [];
  List<GiftOrder> _orders = [];
  GiftItem? _selectedGiftForOrder;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    final gifts = await LocalStore.loadGifts();
    final orders = await LocalStore.loadOrders();
    if (!mounted) return;
    setState(() {
      _gifts = gifts;
      _orders = orders;
      _loading = false;
    });
  }

  Future<void> _addGift(GiftItem item) async {
    final updated = [item, ..._gifts];
    await LocalStore.saveGifts(updated);
    if (!mounted) return;
    setState(() => _gifts = updated);
  }

  Future<void> _deleteGift(String id) async {
    final matches = _gifts.where((g) => g.id == id);
    if (matches.isNotEmpty) {
      final target = matches.first;
      if (!target.isAsset) {
        final f = File(target.imagePath);
        if (f.existsSync()) {
          try {
            f.deleteSync();
          } catch (_) {}
        }
      }
    }
    final updated = _gifts.where((g) => g.id != id).toList();
    await LocalStore.saveGifts(updated);
    if (!mounted) return;
    setState(() => _gifts = updated);
  }

  Future<void> _addOrder(GiftOrder order) async {
    final updated = [order, ..._orders];
    await LocalStore.saveOrders(updated);
    if (!mounted) return;
    setState(() => _orders = updated);
  }

  Future<void> _updateOrderStatus(String code, String status) async {
    final updated = _orders.map((o) {
      if (o.orderCode == code) o.status = status;
      return o;
    }).toList();
    await LocalStore.saveOrders(updated);
    if (!mounted) return;
    setState(() => _orders = updated);
  }

  Future<void> _openAdminGate() async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: kSurfaceWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: kAccentGoldLight),
          ),
          title: const Text('لوحة تحكم المالك', style: TextStyle(color: kTextDark, fontWeight: FontWeight.bold)),
          content: TextField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            obscureText: true,
            decoration: const InputDecoration(hintText: 'أدخل رمز الدخول السري'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء', style: TextStyle(color: kTextMuted))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: kAccentGold, foregroundColor: Colors.white),
              onPressed: () => Navigator.pop(ctx, ctrl.text.trim() == kAdminPin),
              child: const Text('دخول'),
            ),
          ],
        ),
      ),
    );

    if (ok == true && mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Directionality(
            textDirection: TextDirection.rtl,
            child: AdminDashboardScreen(
              gifts: _gifts,
              orders: _orders,
              onAddGift: _addGift,
              onDeleteGift: _deleteGift,
              onUpdateStatus: _updateOrderStatus,
            ),
          ),
        ),
      );
      await _loadAll();
    } else if (ok == false && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرمز غير صحيح')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      GalleryScreen(
        gifts: _gifts,
        loading: _loading,
        onRefresh: _loadAll,
        onOrderGift: (gift) {
          setState(() {
            _selectedGiftForOrder = gift;
            _tabIndex = 1;
          });
        },
      ),
      OrderScreen(
        initialGift: _selectedGiftForOrder,
        onSubmitOrder: _addOrder,
        onOrderSent: () => setState(() => _selectedGiftForOrder = null),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.card_giftcard, color: kAccentGold),
            SizedBox(width: 8),
            Text('هدايا الفخامة', style: TextStyle(fontWeight: FontWeight.bold, color: kTextDark)),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: kAccentGoldLight, height: 1),
        ),
        actions: [
          IconButton(
            tooltip: 'لوحة التحكم',
            icon: const Icon(Icons.admin_panel_settings_outlined, color: kAccentGold),
            onPressed: _openAdminGate,
          ),
        ],
      ),
      body: pages[_tabIndex],
      bottomNavigationBar: NavigationBar(
        backgroundColor: kSurfaceWhite,
        indicatorColor: kSoftCream,
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined, color: kTextMuted),
            selectedIcon: Icon(Icons.auto_awesome, color: kAccentGold),
            label: 'المعرض والجديد',
          ),
          NavigationDestination(
            icon: Icon(Icons.edit_note_outlined, color: kTextMuted),
            selectedIcon: Icon(Icons.edit_note, color: kAccentGold),
            label: 'طلب هدية',
          ),
        ],
      ),
    );
  }
}

class GalleryScreen extends StatelessWidget {
  final List<GiftItem> gifts;
  final bool loading;
  final Future<void> Function() onRefresh;
  final void Function(GiftItem gift) onOrderGift;

  const GalleryScreen({
    super.key,
    required this.gifts,
    required this.loading,
    required this.onRefresh,
    required this.onOrderGift,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator(color: kAccentGold));
    }

    final newGifts = gifts.where((g) => g.isNew).toList();

    return RefreshIndicator(
      color: kAccentGold,
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFFFFF), Color(0xFFF3ECE1)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: kAccentGoldLight),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تشكيلة هدايا راقية',
                  style: TextStyle(color: kAccentGold, fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 6),
                Text(
                  'اختر هديتك من المعرض أو أرفق صورتك الخاصة، وسيتم تجهيز رقم طلب خاص ومشاركته مع واتساب المتجر مباشرة.',
                  style: TextStyle(color: kTextMuted, fontSize: 13.5, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (newGifts.isNotEmpty) ...[
            const Row(
              children: [
                Icon(Icons.fiber_new, color: kAccentGold),
                SizedBox(width: 6),
                Text('وصل حديثًا', style: TextStyle(color: kTextDark, fontSize: 17, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 235,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: newGifts.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (ctx, i) => _GiftBannerCard(gift: newGifts[i], onOrder: () => onOrderGift(newGifts[i])),
              ),
            ),
            const SizedBox(height: 22),
          ],
          const Text(
            'معرض الهدايا',
            style: TextStyle(color: kTextDark, fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: gifts.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.70,
            ),
            itemBuilder: (ctx, i) => _GiftGridCard(gift: gifts[i], onOrder: () => onOrderGift(gifts[i])),
          ),
        ],
      ),
    );
  }
}

class _GiftBannerCard extends StatelessWidget {
  final GiftItem gift;
  final VoidCallback onOrder;

  const _GiftBannerCard({required this.gift, required this.onOrder});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 195,
      decoration: BoxDecoration(
        color: kSurfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kAccentGoldLight),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: buildGiftImage(gift.imagePath, isAsset: gift.isAsset)),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(gift.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, color: kTextDark)),
                const SizedBox(height: 2),
                Text(gift.price, style: const TextStyle(color: kAccentGold, fontSize: 12.5, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kAccentGold,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                    ),
                    onPressed: onOrder,
                    child: const Text('اطلب الآن', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GiftGridCard extends StatelessWidget {
  final GiftItem gift;
  final VoidCallback onOrder;

  const _GiftGridCard({required this.gift, required this.onOrder});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: kSurfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kAccentGoldLight),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                buildGiftImage(gift.imagePath, isAsset: gift.isAsset),
                if (gift.isNew)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: kAccentGold, borderRadius: BorderRadius.circular(8)),
                      child: const Text('جديد', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(gift.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, color: kTextDark, fontSize: 13)),
                const SizedBox(height: 2),
                Text('${gift.category} • ${gift.price}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: kAccentGold, fontSize: 11.5)),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: kAccentGold),
                      foregroundColor: kAccentGold,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                    ),
                    onPressed: onOrder,
                    child: const Text('طلب الهدية', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OrderScreen extends StatefulWidget {
  final GiftItem? initialGift;
  final Future<void> Function(GiftOrder order) onSubmitOrder;
  final VoidCallback onOrderSent;

  const OrderScreen({
    super.key,
    required this.initialGift,
    required this.onSubmitOrder,
    required this.onOrderSent,
  });

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customerName = TextEditingController();
  final _customerPhone = TextEditingController();
  final _recipientName = TextEditingController();
  final _recipientPhone = TextEditingController();
  final _address = TextEditingController();
  final _notes = TextEditingController();

  GiftItem? _chosenGift;
  File? _customPhoto;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _chosenGift = widget.initialGift;
  }

  @override
  void didUpdateWidget(covariant OrderScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialGift != null && widget.initialGift != _chosenGift) {
      setState(() => _chosenGift = widget.initialGift);
    }
  }

  Future<void> _pickCustomPhoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) return;
    setState(() => _customPhoto = File(picked.path));
  }

  String _generateOrderCode() {
    final rnd = Random().nextInt(9000) + 1000;
    final suffix = (DateTime.now().millisecondsSinceEpoch % 100).toString().padLeft(2, '0');
    return 'GFT-$rnd$suffix';
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_chosenGift == null && _customPhoto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر هدية من المعرض أو أرفق صورة من هاتفك')),
      );
      return;
    }

    setState(() => _sending = true);
    try {
      final code = _generateOrderCode();
      String? savedCustomPath;
      if (_customPhoto != null) {
        savedCustomPath = await LocalStore.persistImage(_customPhoto!, 'order_$code');
      }

      final now = DateTime.now();
      final dateStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

      final order = GiftOrder(
        orderCode: code,
        createdAt: dateStr,
        customerName: _customerName.text.trim(),
        customerPhone: _customerPhone.text.trim(),
        recipientName: _recipientName.text.trim(),
        recipientPhone: _recipientPhone.text.trim(),
        address: _address.text.trim(),
        notes: _notes.text.trim(),
        selectedGiftTitle: _chosenGift != null ? '${_chosenGift!.title} (${_chosenGift!.price})' : 'هدية بصورة العميل',
        selectedGiftImagePath: _chosenGift?.imagePath,
        selectedGiftIsAsset: _chosenGift?.isAsset ?? false,
        customImagePath: savedCustomPath,
        status: 'تم الإرسال لواتساب',
      );

      await widget.onSubmitOrder(order);

      final message = StringBuffer()
        ..writeln('🎁 *طلب هدية جديد*')
        ..writeln('رقم الطلب: *${order.orderCode}*')
        ..writeln('التاريخ: ${order.createdAt}')
        ..writeln('الهدية: ${order.selectedGiftTitle}')
        ..writeln('— بيانات العميل —')
        ..writeln('الاسم: ${order.customerName}')
        ..writeln('الجوال: ${order.customerPhone}')
        ..writeln('— بيانات المستلم —')
        ..writeln('الاسم: ${order.recipientName}')
        ..writeln('الجوال: ${order.recipientPhone}')
        ..writeln('العنوان: ${order.address}')
        ..writeln('رقم المتجر: $kStoreWhatsApp');
      if (order.notes.isNotEmpty) {
        message.writeln('ملاحظات: ${order.notes}');
      }

      String? primaryImagePath;
      if (order.customImagePath != null && File(order.customImagePath!).existsSync()) {
        primaryImagePath = order.customImagePath;
      } else if (order.selectedGiftImagePath != null) {
        if (order.selectedGiftIsAsset) {
          final cacheDir = await getTemporaryDirectory();
          final shareDir = Directory('${cacheDir.path}/shared_images');
          if (!shareDir.existsSync()) shareDir.createSync(recursive: true);
          final byteData = await rootBundle.load(order.selectedGiftImagePath!);
          final outFile = File('${shareDir.path}/gift_${order.orderCode}.png');
          await outFile.writeAsBytes(
            byteData.buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes),
          );
          primaryImagePath = outFile.path;
        } else if (File(order.selectedGiftImagePath!).existsSync()) {
          primaryImagePath = order.selectedGiftImagePath;
        }
      }

      const waChannel = MethodChannel('com.bashar.gifts/whatsapp');
      try {
        final rawInstalled = await waChannel.invokeMethod<List<dynamic>>('getInstalledWhatsApps') ?? const [];
        final installed = rawInstalled.map((e) => e.toString()).toList();
        String? selectedPkg;

        if (installed.length > 1 && mounted) {
          selectedPkg = await showDialog<String>(
            context: context,
            builder: (ctx) => Directionality(
              textDirection: TextDirection.rtl,
              child: AlertDialog(
                backgroundColor: kSurfaceWhite,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: const BorderSide(color: kAccentGoldLight),
                ),
                title: const Text('اختر تطبيق واتساب للإرسال', style: TextStyle(color: kTextDark, fontWeight: FontWeight.bold)),
                content: const Text('تم العثور على واتساب العادي وواتساب الأعمال على جهازك. أي منهما تريد استخدامه؟', style: TextStyle(color: kTextMuted)),
                actions: [
                  if (installed.contains('com.whatsapp'))
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: kAccentGold, foregroundColor: Colors.white),
                      onPressed: () => Navigator.pop(ctx, 'com.whatsapp'),
                      child: const Text('واتساب ماسنجر'),
                    ),
                  if (installed.contains('com.whatsapp.w4b'))
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: kTextDark, foregroundColor: Colors.white),
                      onPressed: () => Navigator.pop(ctx, 'com.whatsapp.w4b'),
                      child: const Text('واتساب الأعمال'),
                    ),
                ],
              ),
            ),
          );
          if (selectedPkg == null) {
            return;
          }
        }

        await waChannel.invokeMethod('sendToWhatsApp', {
          'phone': kStoreWhatsApp,
          'text': message.toString(),
          'imagePath': primaryImagePath,
          'packageName': selectedPkg,
        });
      } on PlatformException {
        final uri = Uri.parse('https://wa.me/$kStoreWhatsApp?text=${Uri.encodeComponent(message.toString())}');
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }

      if (!mounted) return;
      _customerName.clear();
      _customerPhone.clear();
      _recipientName.clear();
      _recipientPhone.clear();
      _address.clear();
      _notes.clear();
      setState(() {
        _chosenGift = null;
        _customPhoto = null;
      });
      widget.onOrderSent();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم إنشاء الطلب رقم $code وتجهيز المشاركة')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر إرسال الطلب: $e')),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          if (_chosenGift != null)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: kSurfaceWhite,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: kAccentGold),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: buildGiftImage(_chosenGift!.imagePath, isAsset: _chosenGift!.isAsset, width: 64, height: 64),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_chosenGift!.title, style: const TextStyle(fontWeight: FontWeight.bold, color: kTextDark)),
                        Text(_chosenGift!.price, style: const TextStyle(color: kAccentGold)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: kTextMuted),
                    onPressed: () => setState(() => _chosenGift = null),
                  ),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: kSurfaceWhite,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kAccentGoldLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('إرفاق صورة من هاتفك لصاحب المحل', style: TextStyle(color: kTextDark, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                if (_customPhoto != null)
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(_customPhoto!, height: 180, width: double.infinity, fit: BoxFit.cover),
                      ),
                      Positioned(
                        top: 8,
                        left: 8,
                        child: CircleAvatar(
                          backgroundColor: Colors.white.withOpacity(0.9),
                          child: IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                            onPressed: () => setState(() => _customPhoto = null),
                          ),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: kAccentGold),
                      foregroundColor: kAccentGold,
                    ),
                    onPressed: _pickCustomPhoto,
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: Text(_customPhoto == null ? 'اختيار صورة من الاستوديو' : 'تغيير الصورة المرفقة'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _customerName,
            decoration: const InputDecoration(labelText: 'اسم العميل'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _customerPhone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'رقم جوال العميل'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _recipientName,
            decoration: const InputDecoration(labelText: 'اسم المستلم'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _recipientPhone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'رقم جوال المستلم'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _address,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'العنوان التفصيلي للتوصيل'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _notes,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'عبارة الإهداء أو ملاحظات (اختياري)'),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: kAccentGold,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: _sending ? null : _submit,
              icon: _sending
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.send),
              label: const Text('إرسال الطلب والصور عبر واتساب', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }
}

class AdminDashboardScreen extends StatefulWidget {
  final List<GiftItem> gifts;
  final List<GiftOrder> orders;
  final Future<void> Function(GiftItem item) onAddGift;
  final Future<void> Function(String id) onDeleteGift;
  final Future<void> Function(String code, String status) onUpdateStatus;

  const AdminDashboardScreen({
    super.key,
    required this.gifts,
    required this.orders,
    required this.onAddGift,
    required this.onDeleteGift,
    required this.onUpdateStatus,
  });

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late List<GiftItem> _gifts;
  late List<GiftOrder> _orders;

  final _titleCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _catCtrl = TextEditingController(text: 'هدايا فاخرة');
  File? _pickedGiftImage;
  bool _markAsNew = true;
  bool _savingGift = false;

  static const _statuses = [
    'قيد المراجعة',
    'تم الإرسال لواتساب',
    'قيد التجهيز',
    'تم التوصيل',
    'ملغي',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _gifts = List.of(widget.gifts);
    _orders = List.of(widget.orders);
  }

  Future<void> _pickGiftImage() async {
    final res = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 88);
    if (res == null) return;
    setState(() => _pickedGiftImage = File(res.path));
  }

  Future<void> _saveGift() async {
    if (_pickedGiftImage == null || _titleCtrl.text.trim().isEmpty || _priceCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر صورة واكتب الاسم والسعر')),
      );
      return;
    }

    setState(() => _savingGift = true);
    try {
      final path = await LocalStore.persistImage(_pickedGiftImage!, 'gift');
      final item = GiftItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleCtrl.text.trim(),
        price: _priceCtrl.text.trim(),
        category: _catCtrl.text.trim().isEmpty ? 'هدايا' : _catCtrl.text.trim(),
        imagePath: path,
        isAsset: false,
        isNew: _markAsNew,
      );
      await widget.onAddGift(item);
      if (!mounted) return;
      setState(() {
        _gifts.insert(0, item);
        _titleCtrl.clear();
        _priceCtrl.clear();
        _pickedGiftImage = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تمت إضافة الهدية للمعرض')));
    } finally {
      if (mounted) setState(() => _savingGift = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة تحكم المالك', style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: kAccentGold,
          labelColor: kAccentGold,
          unselectedLabelColor: kTextMuted,
          tabs: const [
            Tab(text: 'إدارة الهدايا'),
            Tab(text: 'الطلبات'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          ListView(
            padding: const EdgeInsets.all(14),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: kSurfaceWhite,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: kAccentGoldLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('إضافة هدية جديدة', style: TextStyle(color: kAccentGold, fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(side: const BorderSide(color: kAccentGold), foregroundColor: kAccentGold),
                      onPressed: _pickGiftImage,
                      icon: const Icon(Icons.photo_outlined),
                      label: Text(_pickedGiftImage == null ? 'اختيار صورة الهدية' : 'تم اختيار الصورة'),
                    ),
                    if (_pickedGiftImage != null) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(_pickedGiftImage!, height: 150, fit: BoxFit.cover),
                      ),
                    ],
                    const SizedBox(height: 10),
                    TextField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'اسم الهدية')),
                    const SizedBox(height: 8),
                    TextField(controller: _priceCtrl, decoration: const InputDecoration(labelText: 'السعر (مثال: 15,000 ر.ي)')),
                    const SizedBox(height: 8),
                    TextField(controller: _catCtrl, decoration: const InputDecoration(labelText: 'التصنيف')),
                    SwitchListTile(
                      activeThumbColor: Colors.white,
                      activeTrackColor: kAccentGold,
                      title: const Text('إظهار في قسم "وصل حديثًا"'),
                      value: _markAsNew,
                      onChanged: (v) => setState(() => _markAsNew = v),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: kAccentGold, foregroundColor: Colors.white),
                      onPressed: _savingGift ? null : _saveGift,
                      child: const Text('حفظ في التطبيق', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ..._gifts.map(
                (g) => Card(
                  color: kSurfaceWhite,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: kAccentGoldLight),
                  ),
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: buildGiftImage(g.imagePath, isAsset: g.isAsset, width: 54, height: 54),
                    ),
                    title: Text(g.title, style: const TextStyle(color: kTextDark, fontWeight: FontWeight.w600)),
                    subtitle: Text('${g.category} • ${g.price}', style: const TextStyle(color: kAccentGold)),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () async {
                        await widget.onDeleteGift(g.id);
                        setState(() => _gifts.removeWhere((item) => item.id == g.id));
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
          _orders.isEmpty
              ? const Center(child: Text('لا توجد طلبات مسجلة بعد', style: TextStyle(color: kTextMuted)))
              : ListView.builder(
                  padding: const EdgeInsets.all(14),
                  itemCount: _orders.length,
                  itemBuilder: (ctx, i) {
                    final o = _orders[i];
                    return Card(
                      color: kSurfaceWhite,
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(color: kAccentGoldLight),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('طلب #${o.orderCode}', style: const TextStyle(color: kAccentGold, fontWeight: FontWeight.bold)),
                                Text(o.createdAt, style: const TextStyle(color: kTextMuted, fontSize: 12)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text('العميل: ${o.customerName} (${o.customerPhone})'),
                            Text('المستلم: ${o.recipientName} (${o.recipientPhone})'),
                            Text('العنوان: ${o.address}'),
                            if (o.selectedGiftTitle != null) Text('الهدية: ${o.selectedGiftTitle}'),
                            if (o.notes.isNotEmpty) Text('ملاحظات: ${o.notes}'),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              value: _statuses.contains(o.status) ? o.status : _statuses.first,
                              decoration: const InputDecoration(labelText: 'حالة الطلب'),
                              items: _statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                              onChanged: (val) async {
                                if (val == null) return;
                                await widget.onUpdateStatus(o.orderCode, val);
                                setState(() => o.status = val);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }
}
