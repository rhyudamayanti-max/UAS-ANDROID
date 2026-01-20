import 'package:flutter/material.dart';
import '../models/menu.dart';
import '../db/database_helper.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  List<Menu> menus = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    refreshMenus();
  }

  // ================= SEED DATA =================
  Future<void> insertMenuAwalJikaKosong() async {
    if (menus.isEmpty) {
      await DatabaseHelper.instance.insertMenu(
        Menu(namaMenu: 'Kue Lapis', harga: 10000),
      );
      await DatabaseHelper.instance.insertMenu(
        Menu(namaMenu: 'Klepon Lumer', harga: 15000),
      );
      await DatabaseHelper.instance.insertMenu(
        Menu(namaMenu: 'Getuk Indri', harga: 17000),
      );
      await DatabaseHelper.instance.insertMenu(
        Menu(namaMenu: 'Putu Ayu', harga: 10000),
      );
    }
  }

  // ================= LOAD DATA =================
  Future<void> refreshMenus() async {
    setState(() => isLoading = true);
    try {
      menus = await DatabaseHelper.instance.getMenus();
      await insertMenuAwalJikaKosong();
      menus = await DatabaseHelper.instance.getMenus();
    } catch (e) {
      debugPrint("Error loading menus: $e");
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // ================= DIALOG =================
  void _showMenuDialog({Menu? menu}) {
    final namaController =
        TextEditingController(text: menu?.namaMenu ?? '');
    final hargaController =
        TextEditingController(text: menu?.harga.toString() ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                menu == null ? 'Tambah Menu Makanan' : 'Edit Menu Makanan',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: namaController,
                decoration: InputDecoration(
                  labelText: 'Nama Menu',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.restaurant_menu),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: hargaController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Harga',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.attach_money),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () async {
                  final namaMenu = namaController.text;
                  final harga = int.tryParse(hargaController.text);

                  if (namaMenu.isNotEmpty && harga != null) {
                    if (menu == null) {
                      await DatabaseHelper.instance.insertMenu(
                        Menu(namaMenu: namaMenu, harga: harga),
                      );
                    } else {
                      await DatabaseHelper.instance.updateMenu(
                        Menu(
                          id: menu.id,
                          namaMenu: namaMenu,
                          harga: harga,
                        ),
                      );
                    }
                    if (mounted) {
                      Navigator.pop(context);
                      refreshMenus();
                    }
                  }
                },
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(menu == null ? 'Simpan' : 'Update'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  // ================= DELETE =================
  Future<void> _deleteMenu(int id) async {
    await DatabaseHelper.instance.deleteMenu(id);
    refreshMenus();
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Menu Makanan")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : menus.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.restaurant,
                          size: 80, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text("Belum ada menu makanan",
                          style: TextStyle(color: Colors.grey.shade600)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: menus.length,
                  itemBuilder: (context, index) {
                    final menu = menus[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: const Icon(Icons.fastfood),
                        title: Text(
                          menu.namaMenu,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text("Harga: Rp ${menu.harga}"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined,
                                  color: Colors.blue),
                              onPressed: () =>
                                  _showMenuDialog(menu: menu),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.red),
                              onPressed: () => _deleteMenu(menu.id!),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showMenuDialog(),
        icon: const Icon(Icons.add),
        label: const Text("Tambah Menu"),
      ),
    );
  }
}
