import 'package:flutter/material.dart';

import 'services/api_service.dart';
import 'pages/admin_panel.dart';

void main() => runApp(const InternetDokonApp());

const primary = Color(0xFF2563EB);
const pageBg = Color(0xFFF7F8FA);

class InternetDokonApp extends StatelessWidget {
  const InternetDokonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Internet Do‘kon",
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: pageBg,
        colorScheme: ColorScheme.fromSeed(seedColor: primary),
        appBarTheme: const AppBarTheme(
          backgroundColor: pageBg,
          surfaceTintColor: Colors.transparent,
          titleTextStyle: TextStyle(
            color: Colors.black87,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: primary, width: 1.5),
          ),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class Product {
  final int id;
  final String name;
  final int price;
  final int? oldPrice;
  final String image;
  final String category;
  final String description;
  final double rating;
  final int stock;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    required this.category,
    required this.description,
    this.oldPrice,
    this.rating = 4.8,
    this.stock = 20,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final categoryData = json['category'];

    return Product(
      id: json['id'] as int,
      name: json['name'] ?? '',
      price: (json['price'] as num).toInt(),
      image: json['imageUrl'] ?? '',
      category: categoryData is Map ? (categoryData['name'] ?? '') : '',
      description: json['description'] ?? '',
      stock: (json['stockQuantity'] as num?)?.toInt() ?? 0,
    );
  }
}

class ShopOrder {
  final String number;
  final DateTime date;
  final List<Product> products;
  final Map<int, int> quantities;
  final int total;
  final String customer;
  final String phone;
  final String address;
  final String status;

  ShopOrder({
    required this.number,
    required this.date,
    required this.products,
    required this.quantities,
    required this.total,
    required this.customer,
    required this.phone,
    required this.address,
    this.status = 'PENDING',
  });
}

String money(int value) {
  final digits = value.toString();
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    out.write(digits[i]);
    final remaining = digits.length - i - 1;
    if (remaining > 0 && remaining % 3 == 0) out.write(' ');
  }
  return "$out so‘m";
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool checking = true;
  bool authenticated = false;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    try {
      final token = await ApiService.getToken();
      if (token != null && token.isNotEmpty) {
        await ApiService.getProfile();
        authenticated = true;
      }
    } catch (_) {
      await ApiService.logout();
      authenticated = false;
    }
    if (mounted) setState(() => checking = false);
  }

  void _onAuthenticated() {
    setState(() => authenticated = true);
  }

  void _onLogout() {
    setState(() => authenticated = false);
  }

  @override
  Widget build(BuildContext context) {
    if (checking) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return authenticated
        ? MainScreen(onLogout: _onLogout)
        : AuthPage(onAuthenticated: _onAuthenticated);
  }
}

class AuthPage extends StatefulWidget {
  final VoidCallback onAuthenticated;
  const AuthPage({super.key, required this.onAuthenticated});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLogin = true;
  bool loading = false;
  bool obscurePassword = true;
  String? error;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      if (isLogin) {
        await ApiService.login(
          email: emailController.text.trim(),
          password: passwordController.text,
        );
      } else {
        await ApiService.register(
          fullName: nameController.text.trim(),
          email: emailController.text.trim(),
          password: passwordController.text,
        );
        await ApiService.login(
          email: emailController.text.trim(),
          password: passwordController.text,
        );
      }
      if (mounted) widget.onAuthenticated();
    } catch (e) {
      if (mounted)
        setState(() => error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: .1),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: const Icon(
                        Icons.shopping_bag,
                        color: primary,
                        size: 42,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      isLogin ? 'Xush kelibsiz!' : 'Hisob yarating',
                      style: const TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      isLogin
                          ? 'Do‘kondan xarid qilish uchun tizimga kiring.'
                          : 'Ro‘yxatdan o‘tib xarid qilishni boshlang.',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 26),
                    if (!isLogin) ...[
                      TextFormField(
                        controller: nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Ism va familiya',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (v) => v == null || v.trim().length < 3
                            ? 'Ism-familiyani kiriting'
                            : null,
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (v) => v == null || !v.contains('@')
                          ? 'Email manzilni to‘g‘ri kiriting'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: passwordController,
                      obscureText: obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Parol',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          onPressed: () => setState(
                            () => obscurePassword = !obscurePassword,
                          ),
                          icon: Icon(
                            obscurePassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                        ),
                      ),
                      validator: (v) => v == null || v.length < 6
                          ? 'Parol kamida 6 ta belgidan iborat bo‘lsin'
                          : null,
                    ),
                    if (error != null) ...[
                      const SizedBox(height: 12),
                      Text(error!, style: const TextStyle(color: Colors.red)),
                    ],
                    const SizedBox(height: 22),
                    SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: loading ? null : submit,
                        child: loading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(isLogin ? 'Kirish' : 'Ro‘yxatdan o‘tish'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: loading
                          ? null
                          : () => setState(() {
                              isLogin = !isLogin;
                              error = null;
                            }),
                      child: Text(
                        isLogin
                            ? 'Hisobingiz yo‘qmi? Ro‘yxatdan o‘ting'
                            : 'Hisobingiz bormi? Tizimga kiring',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  final VoidCallback onLogout;
  const MainScreen({super.key, required this.onLogout});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;
  final Map<int, int> cart = {};
  final Map<int, int> cartItemIds = {};
  final Set<int> favorites = {};
  final List<ShopOrder> orders = [];
  List<Product> products = [];
  List<Map<String, dynamic>> categories = [];
  Map<String, dynamic> profile = {};
  bool loading = true;
  String? loadError;
  bool busy = false;

  int get cartCount => cart.values.fold(0, (sum, count) => sum + count);
  int get cartTotal =>
      products.fold(0, (sum, p) => sum + p.price * (cart[p.id] ?? 0));

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    if (mounted)
      setState(() {
        loading = true;
        loadError = null;
      });
    try {
      final results = await Future.wait([
        ApiService.getProducts(),
        ApiService.getCategories(),
        ApiService.getProfile(),
        ApiService.getCart(),
        ApiService.getOrders(),
      ]);
      final loadedProducts = (results[0] as List)
          .map((e) => Product.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      final loadedCategories = (results[1] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      final loadedProfile = Map<String, dynamic>.from(results[2] as Map);
      _applyCart(Map<String, dynamic>.from(results[3] as Map));
      _applyOrders(
        Map<String, dynamic>.from(results[4] as Map),
        loadedProducts,
      );
      if (!mounted) return;
      setState(() {
        products = loadedProducts;
        categories = loadedCategories;
        profile = loadedProfile;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        loadError = e.toString().replaceFirst('Exception: ', '');
      });
      if (await ApiService.getToken() == null && mounted) widget.onLogout();
    }
  }

  void _applyCart(Map<String, dynamic> data) {
    cart.clear();
    cartItemIds.clear();
    final rawItems = data['items'];
    if (rawItems is List) {
      for (final raw in rawItems) {
        final item = Map<String, dynamic>.from(raw as Map);
        final productId = (item['productId'] as num).toInt();
        cart[productId] = (item['quantity'] as num).toInt();
        cartItemIds[productId] = (item['cartItemId'] as num).toInt();
      }
    }
  }

  void _applyOrders(
    Map<String, dynamic> data,
    List<Product> availableProducts,
  ) {
    orders.clear();
    final rawOrders = data['orders'];
    if (rawOrders is! List) return;
    for (final raw in rawOrders) {
      final json = Map<String, dynamic>.from(raw as Map);
      final orderProducts = <Product>[];
      final quantities = <int, int>{};
      final rawItems = json['items'];
      if (rawItems is List) {
        for (final rawItem in rawItems) {
          final item = Map<String, dynamic>.from(rawItem as Map);
          final id = (item['productId'] as num).toInt();
          final quantity = (item['quantity'] as num).toInt();
          quantities[id] = quantity;
          final existing = availableProducts
              .where((p) => p.id == id)
              .firstOrNull;
          orderProducts.add(
            existing ??
                Product(
                  id: id,
                  name: item['productName']?.toString() ?? 'Mahsulot',
                  price: (item['price'] as num?)?.toInt() ?? 0,
                  image: item['imageUrl']?.toString() ?? '',
                  category: '',
                  description: '',
                  stock: 0,
                ),
          );
        }
      }
      orders.add(
        ShopOrder(
          number: (json['id'] ?? '').toString(),
          date:
              DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
              DateTime.now(),
          products: orderProducts,
          quantities: quantities,
          total: (json['totalPrice'] as num?)?.toInt() ?? 0,
          customer: profile['fullName']?.toString() ?? '',
          phone: json['phone']?.toString() ?? '',
          address: json['deliveryAddress']?.toString() ?? '',
          status: json['status']?.toString() ?? 'PENDING',
        ),
      );
    }
  }

  Future<void> _refreshCart() async {
    final data = await ApiService.getCart();
    if (mounted) setState(() => _applyCart(data));
  }

  Future<void> addToCart(Product product, {int quantity = 1}) async {
    try {
      await ApiService.addToCart(productId: product.id, quantity: quantity);
      await _refreshCart();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${product.name} savatchaga qo‘shildi'),
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      _showError(e);
    }
  }

  Future<void> changeQuantity(int id, int delta) async {
    final next = (cart[id] ?? 0) + delta;
    final itemId = cartItemIds[id];
    if (itemId == null) return;
    try {
      if (next <= 0) {
        await ApiService.removeCart(itemId);
      } else {
        await ApiService.updateCart(cartItemId: itemId, quantity: next);
      }
      await _refreshCart();
    } catch (e) {
      _showError(e);
    }
  }

  void toggleFavorite(Product product) {
    setState(() {
      if (!favorites.add(product.id)) favorites.remove(product.id);
    });
  }

  void _showError(Object error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error.toString().replaceFirst('Exception: ', '')),
        backgroundColor: Colors.red.shade700,
      ),
    );
  }

  void openProduct(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailsPage(
          product: product,
          isFavorite: favorites.contains(product.id),
          onFavorite: () => toggleFavorite(product),
          onAdd: (quantity) => addToCart(product, quantity: quantity),
        ),
      ),
    );
  }

  Future<void> placeOrder({
    required String customer,
    required String phone,
    required String address,
  }) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final response = await ApiService.createOrder(
        deliveryAddress: address,
        phone: phone.replaceAll(' ', ''),
      );
      final orderJson = Map<String, dynamic>.from(response['order'] as Map);
      final orderItems = (orderJson['items'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      final orderProducts = <Product>[];
      final quantities = <int, int>{};
      for (final item in orderItems) {
        final id = (item['productId'] as num).toInt();
        quantities[id] = (item['quantity'] as num).toInt();
        orderProducts.add(
          products.where((p) => p.id == id).firstOrNull ??
              Product(
                id: id,
                name: item['productName']?.toString() ?? 'Mahsulot',
                price: (item['price'] as num).toInt(),
                image: item['imageUrl']?.toString() ?? '',
                category: '',
                description: '',
              ),
        );
      }
      final order = ShopOrder(
        number: (orderJson['id'] ?? '').toString(),
        date:
            DateTime.tryParse(orderJson['createdAt']?.toString() ?? '') ??
            DateTime.now(),
        products: orderProducts,
        quantities: quantities,
        total: (orderJson['totalPrice'] as num?)?.toInt() ?? cartTotal,
        customer: customer,
        phone: phone,
        address: address,
        status: orderJson['status']?.toString() ?? 'PENDING',
      );
      await _refreshCart();
      if (!mounted) return;
      setState(() {
        orders.insert(0, order);
        selectedIndex = 0;
      });
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => OrderSuccessPage(order: order)),
      );
    } catch (e) {
      _showError(e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _logout() async {
    await ApiService.logout();
    if (mounted) widget.onLogout();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (loadError != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off, size: 54, color: Colors.grey),
                const SizedBox(height: 12),
                const Text(
                  'Ma’lumotlarni yuklab bo‘lmadi',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(loadError!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _loadAll,
                  child: const Text('Qayta urinish'),
                ),
                TextButton(
                  onPressed: _logout,
                  child: const Text('Hisobdan chiqish'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final pages = [
      HomePage(
        products: products,
        categories: categories,
        onAdd: (p) => addToCart(p),
        onOpen: openProduct,
        onCategory: () => setState(() => selectedIndex = 1),
        favorites: favorites,
        onFavorite: toggleFavorite,
      ),
      CategoriesPage(
        products: products,
        categories: categories,
        onOpen: openProduct,
        onAdd: (p) => addToCart(p),
        favorites: favorites,
        onFavorite: toggleFavorite,
      ),
      CartPage(
        products: products,
        cart: cart,
        onChange: changeQuantity,
        onCheckout: () {
          if (cart.isEmpty) return;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CheckoutPage(
                products: products,
                cart: Map<int, int>.from(cart),
                total: cartTotal,
                onSubmit: placeOrder,
              ),
            ),
          );
        },
        onOpen: openProduct,
      ),
      ProfilePage(
        favorites: products.where((p) => favorites.contains(p.id)).toList(),
        orders: orders,
        onOpen: openProduct,
        profile: profile,
        onLogout: _logout,
        onOpenAdmin: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AdminPanelPage()),
          );
          if (mounted) await _loadAll();
        },
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: selectedIndex, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) => setState(() => selectedIndex = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Bosh sahifa',
          ),
          const NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view),
            label: 'Kategoriyalar',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_bag),
            ),
            label: 'Savatcha',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final List<Product> products;
  final List<Map<String, dynamic>> categories;
  final void Function(Product) onAdd;
  final void Function(Product) onOpen;
  final VoidCallback onCategory;
  final Set<int> favorites;
  final void Function(Product) onFavorite;

  const HomePage({
    super.key,
    required this.products,
    required this.categories,
    required this.onAdd,
    required this.onOpen,
    required this.onCategory,
    required this.favorites,
    required this.onFavorite,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final searchController = TextEditingController();
  String query = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.products
        .where(
          (p) =>
              p.name.toLowerCase().contains(query.toLowerCase()) ||
              p.category.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Xush kelibsiz!',
                        style: TextStyle(color: Colors.grey),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Onlayn do‘kon',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Yangi bildirishnomalar yo‘q'),
                    ),
                  ),
                  icon: const Icon(Icons.notifications_none),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          sliver: SliverToBoxAdapter(
            child: TextField(
              controller: searchController,
              onChanged: (v) => setState(() => query = v),
              decoration: InputDecoration(
                hintText: 'Mahsulot qidirish...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          searchController.clear();
                          setState(() => query = '');
                        },
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
          ),
        ),
        if (query.isEmpty) ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
            sliver: SliverToBoxAdapter(
              child: Container(
                height: 165,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'MAXSUS TAKLIF',
                            style: TextStyle(color: Colors.white70),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Yangi mahsulotlar\nsiz uchun!',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Spacer(),
                          Text(
                            'Qulay xarid â€” bir joyda',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.shopping_bag,
                      color: Colors.white,
                      size: 70,
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SectionTitle('Kategoriyalar'),
                  TextButton(
                    onPressed: widget.onCategory,
                    child: const Text('Barchasi'),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 102,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                children: widget.categories
                    .map((category) => category['name']?.toString() ?? '')
                    .where((name) => name.isNotEmpty)
                    .map(
                      (name) => CategoryChip(
                        label: name,
                        icon: categoryIcon(name),
                        onTap: widget.onCategory,
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
            sliver: const SliverToBoxAdapter(
              child: SectionTitle('Mashhur mahsulotlar'),
            ),
          ),
        ] else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
            sliver: const SliverToBoxAdapter(
              child: SectionTitle('Qidiruv natijalari'),
            ),
          ),
        if (filtered.isEmpty)
          const SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.search_off,
              title: 'Mahsulot topilmadi',
              subtitle: 'Boshqa nom bilan qidirib ko‘ring',
            ),
          )
        else
          ProductGrid(
            products: filtered,
            onOpen: widget.onOpen,
            onAdd: widget.onAdd,
            favorites: widget.favorites,
            onFavorite: widget.onFavorite,
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
  );
}

class CategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const CategoryChip({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 82,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: primary, size: 27),
          ),
          const SizedBox(height: 7),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(fontSize: 10),
          ),
        ],
      ),
    ),
  );
}

IconData categoryIcon(String name) {
  final value = name.toLowerCase();

  if (value.contains('smartfon')) return Icons.phone_android;
  if (value.contains('noutbuk')) return Icons.laptop;
  if (value.contains('televizor')) return Icons.tv;
  if (value.contains('planshet')) return Icons.tablet_android;
  if (value.contains('aksessuar')) return Icons.headphones;
  if (value.contains('maishiy')) return Icons.kitchen;
  if (value.contains('audio')) return Icons.headphones;
  if (value.contains('kompyuter')) return Icons.desktop_windows;
  if (value.contains('soat')) return Icons.watch;
  if (value.contains('foto')) return Icons.camera_alt;

  return Icons.category;
}

class ProductGrid extends StatelessWidget {
  final List<Product> products;
  final void Function(Product) onOpen;
  final void Function(Product) onAdd;
  final Set<int> favorites;
  final void Function(Product) onFavorite;

  const ProductGrid({
    super.key,
    required this.products,
    required this.onOpen,
    required this.onAdd,
    required this.favorites,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    sliver: SliverGrid(
      delegate: SliverChildBuilderDelegate((context, index) {
        final product = products[index];
        return ProductCard(
          product: product,
          isFavorite: favorites.contains(product.id),
          onTap: () => onOpen(product),
          onAdd: () => onAdd(product),
          onFavorite: () => onFavorite(product),
        );
      }, childCount: products.length),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: .66,
      ),
    ),
  );
}

class ProductCard extends StatelessWidget {
  final Product product;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onAdd;
  final VoidCallback onFavorite;

  const ProductCard({
    super.key,
    required this.product,
    required this.isFavorite,
    required this.onTap,
    required this.onAdd,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(child: ProductImage(url: product.image)),
                  Positioned(
                    right: 5,
                    top: 5,
                    child: Material(
                      color: Colors.white.withValues(alpha: .92),
                      shape: const CircleBorder(),
                      child: IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: onFavorite,
                        icon: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? Colors.red : Colors.black54,
                          size: 19,
                        ),
                      ),
                    ),
                  ),
                  if (product.oldPrice != null)
                    Positioned(
                      left: 6,
                      top: 7,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: const Text(
                          'Chegirma',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 9),
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 15),
                const SizedBox(width: 3),
                Text(
                  product.rating.toString(),
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              money(product.price),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: primary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            Row(
              children: [
                if (product.oldPrice != null)
                  Expanded(
                    child: Text(
                      money(product.oldPrice!),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9,
                        color: Colors.grey,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ),
                IconButton(
                  onPressed: onAdd,
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: 34,
                    minHeight: 34,
                  ),
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.add_circle, color: primary, size: 27),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class ProductImage extends StatelessWidget {
  final String url;
  const ProductImage({super.key, required this.url});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(13),
    child: Image.network(
      url,
      fit: BoxFit.cover,
      width: double.infinity,
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : const ColoredBox(
              color: Color(0xFFE8EDF7),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
      errorBuilder: (_, __, ___) => const ColoredBox(
        color: Color(0xFFE8EDF7),
        child: Center(
          child: Icon(
            Icons.image_not_supported_outlined,
            color: Colors.grey,
            size: 35,
          ),
        ),
      ),
    ),
  );
}

class ProductDetailsPage extends StatefulWidget {
  final Product product;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final void Function(int) onAdd;

  const ProductDetailsPage({
    super.key,
    required this.product,
    required this.isFavorite,
    required this.onFavorite,
    required this.onAdd,
  });

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  int quantity = 1;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mahsulot haqida'),
        actions: [
          IconButton(
            onPressed: widget.onFavorite,
            icon: Icon(
              widget.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: widget.isFavorite ? Colors.red : null,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: AspectRatio(
              aspectRatio: 1.08,
              child: ProductImage(url: p.image),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  p.name,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Icon(Icons.star, color: Colors.amber),
              Text('${p.rating}'),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            money(p.price),
            style: const TextStyle(
              color: primary,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (p.oldPrice != null) ...[
            const SizedBox(height: 4),
            Text(
              money(p.oldPrice!),
              style: const TextStyle(
                color: Colors.grey,
                decoration: TextDecoration.lineThrough,
              ),
            ),
          ],
          const SizedBox(height: 18),
          const Divider(),
          const Text(
            'Mahsulot haqida',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            p.description,
            style: const TextStyle(color: Colors.black54, height: 1.5),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(
                Icons.inventory_2_outlined,
                color: Colors.green,
                size: 19,
              ),
              const SizedBox(width: 7),
              Text(
                'Mavjud: ${p.stock} dona',
                style: const TextStyle(color: Colors.green),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              const Text(
                'Miqdori',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              QuantitySelector(
                quantity: quantity,
                onMinus: () => setState(() {
                  if (quantity > 1) quantity--;
                }),
                onPlus: () => setState(() {
                  if (quantity < p.stock) quantity++;
                }),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 54,
            child: FilledButton.icon(
              onPressed: () {
                widget.onAdd(quantity);
                Navigator.pop(context);
              },
              icon: const Icon(Icons.shopping_bag_outlined),
              label: Text('Savatchaga qo‘shish • ${money(p.price * quantity)}'),
            ),
          ),
        ],
      ),
    );
  }
}

class QuantitySelector extends StatelessWidget {
  final int quantity;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  const QuantitySelector({
    super.key,
    required this.quantity,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: const Color(0xFFEFF6FF),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: onMinus,
          icon: const Icon(Icons.remove, size: 18),
          visualDensity: VisualDensity.compact,
        ),
        Text('$quantity', style: const TextStyle(fontWeight: FontWeight.bold)),
        IconButton(
          onPressed: onPlus,
          icon: const Icon(Icons.add, size: 18),
          visualDensity: VisualDensity.compact,
        ),
      ],
    ),
  );
}

class CategoriesPage extends StatefulWidget {
  final List<Product> products;
  final List<Map<String, dynamic>> categories;
  final void Function(Product) onOpen;
  final void Function(Product) onAdd;
  final Set<int> favorites;
  final void Function(Product) onFavorite;
  const CategoriesPage({
    super.key,
    required this.products,
    required this.categories,
    required this.onOpen,
    required this.onAdd,
    required this.favorites,
    required this.onFavorite,
  });

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  String selected = 'Barchasi';

  @override
  Widget build(BuildContext context) {
    final categoryNames = [
      'Barchasi',
      ...widget.categories
          .map((category) => category['name']?.toString() ?? '')
          .where((name) => name.isNotEmpty),
    ];

    final activeCategory = categoryNames.contains(selected)
        ? selected
        : 'Barchasi';

    final filtered = activeCategory == 'Barchasi'
        ? widget.products
        : widget.products.where((p) => p.category == activeCategory).toList();

    return CustomScrollView(
      slivers: [
        const SliverAppBar(
          pinned: true,
          title: Text('Kategoriyalar'),
          backgroundColor: pageBg,
          surfaceTintColor: Colors.transparent,
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 55,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              children: categoryNames
                  .map(
                    (name) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        avatar: Icon(
                          name == 'Barchasi' ? Icons.apps : categoryIcon(name),
                          size: 17,
                        ),
                        label: Text(name),
                        selected: activeCategory == name,
                        onSelected: (_) => setState(() => selected = name),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          sliver: SliverToBoxAdapter(
            child: SectionTitle('$activeCategory mahsulotlari'),
          ),
        ),
        if (filtered.isEmpty)
          const SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'Mahsulot yo‘q',
              subtitle: 'Bu kategoriyada hozircha mahsulot mavjud emas',
            ),
          )
        else
          ProductGrid(
            products: filtered,
            onOpen: widget.onOpen,
            onAdd: widget.onAdd,
            favorites: widget.favorites,
            onFavorite: widget.onFavorite,
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

class CartPage extends StatelessWidget {
  final List<Product> products;
  final Map<int, int> cart;
  final void Function(int, int) onChange;
  final VoidCallback onCheckout;
  final void Function(Product) onOpen;

  const CartPage({
    super.key,
    required this.products,
    required this.cart,
    required this.onChange,
    required this.onCheckout,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final items = products.where((p) => (cart[p.id] ?? 0) > 0).toList();
    final total = items.fold<int>(0, (sum, p) => sum + p.price * cart[p.id]!);

    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(title: const Text('Savatcha')),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Savatcha hozircha bo‘sh',
              subtitle: 'Yoqtirgan mahsulotlaringizni savatchaga qo‘shing',
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final p = items[index];
                      final q = cart[p.id]!;
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(17),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 86,
                              height: 86,
                              child: ProductImage(url: p.image),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  InkWell(
                                    onTap: () => onOpen(p),
                                    child: Text(
                                      p.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    money(p.price),
                                    style: const TextStyle(
                                      color: primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  QuantitySelector(
                                    quantity: q,
                                    onMinus: () => onChange(p.id, -1),
                                    onPlus: () => onChange(p.id, 1),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => onChange(p.id, -q),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(22),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Jami summa',
                              style: TextStyle(fontSize: 16),
                            ),
                            Text(
                              money(total),
                              style: const TextStyle(
                                color: primary,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: FilledButton(
                            onPressed: onCheckout,
                            child: const Text('Buyurtma berish'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class CheckoutPage extends StatefulWidget {
  final List<Product> products;
  final Map<int, int> cart;
  final int total;
  final Future<void> Function({
    required String customer,
    required String phone,
    required String address,
  })
  onSubmit;

  const CheckoutPage({
    super.key,
    required this.products,
    required this.cart,
    required this.total,
    required this.onSubmit,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  String payment = 'Yetkazilganda naqd pul';
  bool submitting = false;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.products
        .where((p) => widget.cart.containsKey(p.id))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Buyurtmani rasmiylashtirish')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SectionTitle('Yetkazib berish ma’lumotlari'),
            const SizedBox(height: 14),
            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Ism va familiya',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (v) => v == null || v.trim().length < 3
                  ? 'Ism-familiyani kiriting'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Telefon raqam',
                prefixIcon: Icon(Icons.phone_outlined),
                hintText: '+998 90 123 45 67',
              ),
              validator: (v) =>
                  v == null || v.replaceAll(RegExp(r'\D'), '').length < 9
                  ? 'Telefon raqamni to‘g‘ri kiriting'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: addressController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Yetkazib berish manzili',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              validator: (v) => v == null || v.trim().length < 8
                  ? 'Manzilni to‘liq kiriting'
                  : null,
            ),
            const SizedBox(height: 24),
            const SectionTitle('To‘lov usuli'),
            const SizedBox(height: 8),
            RadioListTile<String>(
              contentPadding: EdgeInsets.zero,
              value: 'Yetkazilganda naqd pul',
              groupValue: payment,
              onChanged: (v) => setState(() => payment = v!),
              title: const Text('Yetkazilganda naqd pul'),
              secondary: const Icon(Icons.payments_outlined),
            ),
            RadioListTile<String>(
              contentPadding: EdgeInsets.zero,
              value: 'Karta orqali (keyin ulanadi)',
              groupValue: payment,
              onChanged: (v) => setState(() => payment = v!),
              title: const Text('Karta orqali'),
              subtitle: const Text('Onlayn to‘lov backend bosqichida ulanadi'),
              secondary: const Icon(Icons.credit_card),
            ),
            const SizedBox(height: 20),
            const SectionTitle('Buyurtma tarkibi'),
            const SizedBox(height: 8),
            ...items.map(
              (p) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Expanded(child: Text('${p.name} Ã— ${widget.cart[p.id]}')),
                    Text(money(p.price * widget.cart[p.id]!)),
                  ],
                ),
              ),
            ),
            const Divider(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Jami to‘lov',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                ),
                Text(
                  money(widget.total),
                  style: const TextStyle(
                    color: primary,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: submitting
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate()) return;
                        setState(() => submitting = true);
                        try {
                          await widget.onSubmit(
                            customer: nameController.text.trim(),
                            phone: phoneController.text.trim(),
                            address: addressController.text.trim(),
                          );
                        } finally {
                          if (mounted) setState(() => submitting = false);
                        }
                      },
                child: submitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Buyurtmani tasdiqlash'),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class OrderSuccessPage extends StatelessWidget {
  final ShopOrder order;
  const OrderSuccessPage({super.key, required this.order});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 94,
                height: 94,
                decoration: const BoxDecoration(
                  color: Color(0xFFDCFCE7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 60,
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Buyurtma qabul qilindi!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                'Buyurtmangiz muvaffaqiyatli rasmiylashtirildi.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      'Buyurtma â„– ${order.number}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      money(order.total),
                      style: const TextStyle(
                        color: primary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Qabul qiluvchi: ${order.customer}'),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: () =>
                      Navigator.of(context).popUntil((route) => route.isFirst),
                  child: const Text('Bosh sahifaga qaytish'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class ProfilePage extends StatelessWidget {
  final List<Product> favorites;
  final List<ShopOrder> orders;
  final void Function(Product) onOpen;
  final Map<String, dynamic> profile;
  final VoidCallback onLogout;
  final VoidCallback? onOpenAdmin;

  const ProfilePage({
    super.key,
    required this.favorites,
    required this.orders,
    required this.onOpen,
    required this.profile,
    required this.onLogout,
    this.onOpenAdmin,
  });

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      const SliverAppBar(
        pinned: true,
        title: Text('Profil'),
        backgroundColor: pageBg,
        surfaceTintColor: Colors.transparent,
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [primary, Color(0xFF1D4ED8)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 29,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.person, color: Colors.white, size: 32),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile['fullName']?.toString() ?? 'Foydalanuvchi',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profile['email']?.toString() ??
                            'Xaridlaringiz va sevimlilar',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverToBoxAdapter(
          child: Row(
            children: [
              Expanded(
                child: _ProfileStat(
                  icon: Icons.receipt_long_outlined,
                  label: 'Buyurtmalar',
                  value: '${orders.length}',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ProfileStat(
                  icon: Icons.favorite_border,
                  label: 'Sevimlilar',
                  value: '${favorites.length}',
                ),
              ),
            ],
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
        sliver: const SliverToBoxAdapter(
          child: SectionTitle('Buyurtmalar tarixi'),
        ),
      ),
      if (orders.isEmpty)
        const SliverToBoxAdapter(
          child: EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'Buyurtmalar mavjud emas',
            subtitle: 'Rasmiylashtirgan buyurtmalaringiz shu yerda ko‘rinadi',
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final order = orders[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Color(0xFFEFF6FF),
                      child: Icon(Icons.shopping_bag_outlined, color: primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Buyurtma â„– ${order.number}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${order.products.length} xil mahsulot',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      money(order.total),
                      style: const TextStyle(
                        color: primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              );
            }, childCount: orders.length),
          ),
        ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
        sliver: const SliverToBoxAdapter(
          child: SectionTitle('Sevimli mahsulotlar'),
        ),
      ),
      if (favorites.isEmpty)
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: Text(
                'Hozircha sevimli mahsulot yo‘q',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => ListTile(
                contentPadding: const EdgeInsets.symmetric(vertical: 5),
                leading: SizedBox(
                  width: 55,
                  height: 55,
                  child: ProductImage(url: favorites[index].image),
                ),
                title: Text(favorites[index].name),
                subtitle: Text(money(favorites[index].price)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => onOpen(favorites[index]),
              ),
              childCount: favorites.length,
            ),
          ),
        ),
      if (profile['role']?.toString().toUpperCase() == 'ADMIN')
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
          sliver: SliverToBoxAdapter(
            child: OutlinedButton.icon(
              onPressed: onOpenAdmin,
              icon: const Icon(Icons.admin_panel_settings_outlined),
              label: const Text('Admin Panel'),
            ),
          ),
        ),

      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        sliver: SliverToBoxAdapter(
          child: OutlinedButton.icon(
            onPressed: onLogout,
            icon: const Icon(Icons.logout),
            label: const Text('Hisobdan chiqish'),
            style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
          ),
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 10)),
    ],
  );
}

class _ProfileStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _ProfileStat({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        Icon(icon, color: primary),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                label,
                style: const TextStyle(color: Colors.grey, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 72, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 7),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      ),
    ),
  );
}

extension FirstOrNullExtension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
