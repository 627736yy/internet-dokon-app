import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AdminPanelPage extends StatefulWidget {
  const AdminPanelPage({super.key});

  @override
  State<AdminPanelPage> createState() => _AdminPanelPageState();
}

class _AdminPanelPageState extends State<AdminPanelPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  bool loading = true;
  bool busy = false;

  List<dynamic> products = [];
  List<dynamic> categories = [];
  List<dynamic> orders = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadAll();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _message(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _loadAll() async {
    setState(() => loading = true);

    try {
      final results = await Future.wait([
        ApiService.getProducts(),
        ApiService.getCategories(),
        ApiService.getAdminOrders(),
      ]);

      final orderResult = Map<String, dynamic>.from(results[2] as Map);

      if (!mounted) return;

      setState(() {
        products = List<dynamic>.from(results[0] as List);
        categories = List<dynamic>.from(results[1] as List);
        orders = List<dynamic>.from(orderResult['orders'] ?? []);
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      _message('Ma’lumotlarni yuklashda xatolik: $e');
    }
  }

  Future<void> _runAction(Future<dynamic> Function() action) async {
    if (busy) return;

    setState(() => busy = true);

    try {
      await action();
      await _loadAll();
      _message('Amal muvaffaqiyatli bajarildi');
    } catch (e) {
      _message('Xatolik: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _productDialog({Map<String, dynamic>? product}) async {
    final name = TextEditingController(text: product?['name']?.toString() ?? '');
    final description = TextEditingController(
      text: product?['description']?.toString() ?? '',
    );
    final price = TextEditingController(
      text: product?['price']?.toString() ?? '',
    );
    final image = TextEditingController(
      text: product?['imageUrl']?.toString() ?? '',
    );
    final stock = TextEditingController(
      text: product?['stockQuantity']?.toString() ?? '0',
    );

    int? categoryId = product?['category'] is Map
        ? (product!['category']['id'] as num?)?.toInt()
        : null;

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(product == null ? 'Mahsulot qo‘shish' : 'Mahsulotni tahrirlash'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _field(name, 'Mahsulot nomi'),
                    _field(description, 'Tavsif', maxLines: 3),
                    _field(price, 'Narxi', number: true),
                    _field(image, 'Rasm URL manzili'),
                    _field(stock, 'Ombordagi soni', number: true),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      value: categoryId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Kategoriya',
                        border: OutlineInputBorder(),
                      ),
                      items: categories.map((item) {
                        final c = Map<String, dynamic>.from(item);
                        return DropdownMenuItem<int>(
                          value: (c['id'] as num).toInt(),
                          child: Text(c['name']?.toString() ?? ''),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() => categoryId = value);
                      },
                      validator: (value) =>
                          value == null ? 'Kategoriyani tanlang' : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Bekor qilish'),
            ),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final parsedPrice = double.tryParse(price.text.trim());
                final parsedStock = int.tryParse(stock.text.trim());

                if (parsedPrice == null || parsedPrice <= 0 ||
                    parsedStock == null || parsedStock < 0) {
                  _message('Narx yoki mahsulot sonini to‘g‘ri kiriting');
                  return;
                }

                Navigator.pop(dialogContext);

                await _runAction(() async {
                  if (product == null) {
                    return ApiService.adminCreateProduct(
                      name: name.text.trim(),
                      description: description.text.trim(),
                      price: parsedPrice,
                      imageUrl: image.text.trim(),
                      stockQuantity: parsedStock,
                      categoryId: categoryId!,
                    );
                  }

                  return ApiService.adminUpdateProduct(
                    id: (product['id'] as num).toInt(),
                    name: name.text.trim(),
                    description: description.text.trim(),
                    price: parsedPrice,
                    imageUrl: image.text.trim(),
                    stockQuantity: parsedStock,
                    categoryId: categoryId!,
                  );
                });
              },
              child: const Text('Saqlash'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool number = false,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: number
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) =>
            value == null || value.trim().isEmpty ? 'Bu maydonni to‘ldiring' : null,
      ),
    );
  }

  Future<void> _categoryDialog({Map<String, dynamic>? category}) async {
    final name = TextEditingController(
      text: category?['name']?.toString() ?? '',
    );
    final image = TextEditingController(
      text: category?['imageUrl']?.toString() ?? '',
    );
    final description = TextEditingController(
      text: category?['description']?.toString() ?? '',
    );
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(category == null ? 'Kategoriya qo‘shish' : 'Kategoriyani tahrirlash'),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _field(name, 'Kategoriya nomi'),
                  _field(image, 'Rasm URL manzili'),
                  _field(description, 'Tavsif', maxLines: 3),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Bekor qilish'),
          ),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(dialogContext);

              await _runAction(() async {
                if (category == null) {
                  return ApiService.adminCreateCategory(
                    name: name.text.trim(),
                    imageUrl: image.text.trim(),
                    description: description.text.trim(),
                  );
                }

                return ApiService.adminUpdateCategory(
                  id: (category['id'] as num).toInt(),
                  name: name.text.trim(),
                  imageUrl: image.text.trim(),
                  description: description.text.trim(),
                );
              });
            },
            child: const Text('Saqlash'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    String title,
    Future<dynamic> Function() action,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('O‘chirishni tasdiqlaysizmi?'),
        content: Text('$title o‘chirilsinmi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Yo‘q'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Ha, o‘chirish'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _runAction(action);
    }
  }

  Widget _productsTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _productDialog(),
              icon: const Icon(Icons.add),
              label: const Text('Yangi mahsulot qo‘shish'),
            ),
          ),
        ),
        Expanded(
          child: products.isEmpty
              ? const Center(child: Text('Mahsulotlar mavjud emas'))
              : ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final p = Map<String, dynamic>.from(products[index]);
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.inventory_2_outlined),
                        ),
                        title: Text(p['name']?.toString() ?? ''),
                        subtitle: Text(
                          'Narxi: ${p['price']} so‘m\n'
                          'Soni: ${p['stockQuantity'] ?? 0}',
                        ),
                        isThreeLine: true,
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'edit') {
                              _productDialog(product: p);
                            } else if (value == 'delete') {
                              _confirmDelete(
                                p['name']?.toString() ?? 'Mahsulot',
                                () => ApiService.adminDeleteProduct(
                                  (p['id'] as num).toInt(),
                                ),
                              );
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: Text('Tahrirlash'),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('O‘chirish'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _categoriesTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _categoryDialog(),
              icon: const Icon(Icons.add),
              label: const Text('Yangi kategoriya qo‘shish'),
            ),
          ),
        ),
        Expanded(
          child: categories.isEmpty
              ? const Center(child: Text('Kategoriyalar mavjud emas'))
              : ListView.builder(
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final c = Map<String, dynamic>.from(categories[index]);
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.category_outlined),
                        ),
                        title: Text(c['name']?.toString() ?? ''),
                        subtitle: Text(c['description']?.toString() ?? ''),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'edit') {
                              _categoryDialog(category: c);
                            } else if (value == 'delete') {
                              _confirmDelete(
                                c['name']?.toString() ?? 'Kategoriya',
                                () => ApiService.adminDeleteCategory(
                                  (c['id'] as num).toInt(),
                                ),
                              );
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: Text('Tahrirlash'),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('O‘chirish'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  List<String> _availableStatuses(String current) {
    switch (current) {
      case 'PENDING':
        return ['CONFIRMED', 'CANCELLED'];
      case 'CONFIRMED':
        return ['SHIPPED', 'CANCELLED'];
      case 'SHIPPED':
        return ['DELIVERED'];
      default:
        return [];
    }
  }

  String _statusName(String status) {
    switch (status) {
      case 'PENDING':
        return 'Kutilmoqda';
      case 'CONFIRMED':
        return 'Tasdiqlandi';
      case 'SHIPPED':
        return 'Yetkazilmoqda';
      case 'DELIVERED':
        return 'Yetkazildi';
      case 'CANCELLED':
        return 'Bekor qilindi';
      default:
        return status;
    }
  }

  Widget _ordersTab() {
    return orders.isEmpty
        ? const Center(child: Text('Buyurtmalar mavjud emas'))
        : ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = Map<String, dynamic>.from(orders[index]);
              final status = order['status']?.toString() ?? 'PENDING';
              final available = _availableStatuses(status);
              final items = order['items'] is List
                  ? List<dynamic>.from(order['items'])
                  : <dynamic>[];

              return Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Buyurtma #${order['id']}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text('Mijoz: ${order['userFullName'] ?? ''}'),
                      Text('Email: ${order['userEmail'] ?? ''}'),
                      Text('Telefon: ${order['phone'] ?? ''}'),
                      Text('Manzil: ${order['deliveryAddress'] ?? ''}'),
                      Text('Jami: ${order['totalPrice'] ?? 0} so‘m'),
                      const SizedBox(height: 8),
                      const Text(
                        'Mahsulotlar:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      ...items.map((item) {
                        final i = Map<String, dynamic>.from(item);
                        return Text(
                          '• ${i['productName'] ?? i['name'] ?? 'Mahsulot'} '
                          '× ${i['quantity'] ?? 1}',
                        );
                      }),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Text('Holati: '),
                          Expanded(
                            child: Text(
                              _statusName(status),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (available.isNotEmpty)
                            PopupMenuButton<String>(
                              tooltip: 'Holatni o‘zgartirish',
                              icon: const Icon(Icons.edit),
                              onSelected: (newStatus) {
                                _runAction(
                                  () => ApiService.adminUpdateOrderStatus(
                                    orderId: (order['id'] as num).toInt(),
                                    status: newStatus,
                                  ),
                                );
                              },
                              itemBuilder: (_) => available.map((s) {
                                return PopupMenuItem<String>(
                                  value: s,
                                  child: Text(_statusName(s)),
                                );
                              }).toList(),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        actions: [
          IconButton(
            onPressed: busy || loading ? null : _loadAll,
            icon: const Icon(Icons.refresh),
            tooltip: 'Yangilash',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.inventory_2), text: 'Mahsulotlar'),
            Tab(icon: Icon(Icons.category), text: 'Kategoriyalar'),
            Tab(icon: Icon(Icons.receipt_long), text: 'Buyurtmalar'),
          ],
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                TabBarView(
                  controller: _tabController,
                  children: [
                    _productsTab(),
                    _categoriesTab(),
                    _ordersTab(),
                  ],
                ),
                if (busy)
                  const Align(
                    alignment: Alignment.topCenter,
                    child: LinearProgressIndicator(),
                  ),
              ],
            ),
    );
  }
}
