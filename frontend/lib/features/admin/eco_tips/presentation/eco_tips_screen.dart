import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/features/eco_tips/domain/entities/eco_tip_entity.dart';
import 'package:smart_emission_tracker/features/eco_tips/domain/usecases/create_eco_tip_usecase.dart';
import 'package:smart_emission_tracker/features/eco_tips/domain/usecases/delete_eco_tip_usecase.dart';
import 'package:smart_emission_tracker/features/eco_tips/domain/usecases/get_admin_eco_tips_usecase.dart';
import 'package:smart_emission_tracker/features/eco_tips/domain/usecases/update_eco_tip_usecase.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Halaman admin untuk mengelola daftar tips yang tampil di carousel "Tips
/// Ramah Lingkungan" pada beranda & halaman Pengukuran Emisi sisi pengguna.
class EcoTipsScreen extends StatefulWidget {
  const EcoTipsScreen({super.key});

  @override
  State<EcoTipsScreen> createState() => _EcoTipsScreenState();
}

class _EcoTipsScreenState extends State<EcoTipsScreen> {
  bool _isLoading = true;
  List<EcoTipEntity> _tips = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final result = await sl<GetAdminEcoTipsUseCase>().call(NoParams());
    if (!mounted) return;
    result.fold(
      (failure) {
        setState(() => _isLoading = false);
        CommonUtils.showSnackbar(
          context: context,
          content: failure.message,
          bgColor: colorDanger,
        );
      },
      (tips) => setState(() {
        _isLoading = false;
        _tips = tips;
      }),
    );
  }

  Future<void> _openForm({EcoTipEntity? tip}) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => _EcoTipFormDialog(tip: tip),
    );
    if (result == true) _load();
  }

  Future<void> _delete(EcoTipEntity tip) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus tips ini?'),
        content: Text(tip.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus', style: TextStyle(color: colorDanger)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final result = await sl<DeleteEcoTipUseCase>().call(tip.id);
    if (!mounted) return;
    result.fold(
      (failure) => CommonUtils.showSnackbar(
        context: context,
        content: failure.message,
        bgColor: colorDanger,
      ),
      (_) {
        CommonUtils.showSnackbar(context: context, content: 'Tips dihapus');
        _load();
      },
    );
  }

  Future<void> _toggleActive(EcoTipEntity tip, bool value) async {
    final result = await sl<UpdateEcoTipUseCase>().call(
      UpdateEcoTipParams(
        id: tip.id,
        title: tip.title,
        description: tip.description,
        sortOrder: tip.sortOrder,
        isActive: value,
      ),
    );
    if (!mounted) return;
    result.fold(
      (failure) => CommonUtils.showSnackbar(
        context: context,
        content: failure.message,
        bgColor: colorDanger,
      ),
      (_) => _load(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Kelola Tips Ramah Lingkungan',
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: const Color(0xFF4C35F5),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Tambah Tips', style: TextStyle(color: Colors.white)),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 4,
        selectedItemColor: kPrimaryColor,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        selectedFontSize: 10,
        unselectedFontSize: 10,
        iconSize: 22,
        onTap: (index) {
          if (index == 4) {
            context.pop();
            return;
          }
          context.go(Routes.adminHome, extra: index);
        },
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.grid_view), label: 'Dashboard'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: 'User'),
          BottomNavigationBarItem(
              icon: Icon(Icons.directions_car_outlined), label: 'Kendaraan'),
          BottomNavigationBarItem(
              icon: Icon(Icons.assignment_outlined), label: 'Laporan'),
          BottomNavigationBarItem(
              icon: Icon(Icons.account_circle_outlined), label: 'Profile'),
        ],
      ),
      body: SafeArea(
        child: Skeletonizer(
          enabled: _isLoading,
          child: _tips.isEmpty && !_isLoading
              ? Center(
                  child: Text(
                    'Belum ada tips. Tekan "Tambah Tips" untuk membuat.',
                    style: TextStyle(color: textColor.withAlpha(160)),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  itemCount: _isLoading ? 3 : _tips.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    if (_isLoading) {
                      return Container(
                        height: 84,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF14162A)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      );
                    }
                    final tip = _tips[i];
                    return _EcoTipTile(
                      tip: tip,
                      textColor: textColor,
                      onEdit: () => _openForm(tip: tip),
                      onDelete: () => _delete(tip),
                      onToggleActive: (value) => _toggleActive(tip, value),
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class _EcoTipTile extends StatelessWidget {
  final EcoTipEntity tip;
  final Color textColor;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggleActive;

  const _EcoTipTile({
    required this.tip,
    required this.textColor,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleActive,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF14162A) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white12 : const Color(0xFFE8ECF4),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tip.title,
                  style: TextStyle(
                      color: textColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  tip.description,
                  style: TextStyle(
                      color: textColor.withAlpha(160), fontSize: 12),
                ),
                const SizedBox(height: 6),
                Text(
                  'Urutan: ${tip.sortOrder}',
                  style: TextStyle(
                      color: textColor.withAlpha(120), fontSize: 11),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Switch(value: tip.isActive, onChanged: onToggleActive),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: onEdit,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline,
                        size: 20, color: colorDanger),
                    onPressed: onDelete,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EcoTipFormDialog extends StatefulWidget {
  final EcoTipEntity? tip;

  const _EcoTipFormDialog({this.tip});

  @override
  State<_EcoTipFormDialog> createState() => _EcoTipFormDialogState();
}

class _EcoTipFormDialogState extends State<_EcoTipFormDialog> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late final TextEditingController _sortController;
  late bool _isActive;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final tip = widget.tip;
    _titleController = TextEditingController(text: tip?.title ?? '');
    _descController = TextEditingController(text: tip?.description ?? '');
    _sortController =
        TextEditingController(text: (tip?.sortOrder ?? 0).toString());
    _isActive = tip?.isActive ?? true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _sortController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_key.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);

    final sortOrder = int.tryParse(_sortController.text.trim()) ?? 0;
    final tip = widget.tip;
    final result = tip == null
        ? await sl<CreateEcoTipUseCase>().call(CreateEcoTipParams(
            title: _titleController.text.trim(),
            description: _descController.text.trim(),
            sortOrder: sortOrder,
            isActive: _isActive,
          ))
        : await sl<UpdateEcoTipUseCase>().call(UpdateEcoTipParams(
            id: tip.id,
            title: _titleController.text.trim(),
            description: _descController.text.trim(),
            sortOrder: sortOrder,
            isActive: _isActive,
          ));

    if (!mounted) return;
    setState(() => _isSaving = false);

    result.fold(
      (failure) => CommonUtils.showSnackbar(
        context: context,
        content: failure.message,
        bgColor: colorDanger,
      ),
      (_) => Navigator.of(context).pop(true),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.tip == null ? 'Tambah Tips' : 'Ubah Tips'),
      content: Form(
        key: _key,
        child: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                maxLength: 100,
                decoration: const InputDecoration(labelText: 'Judul'),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Field harus diisi' : null,
              ),
              TextFormField(
                controller: _descController,
                maxLength: 500,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Isi Tips'),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Field harus diisi' : null,
              ),
              TextFormField(
                controller: _sortController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'Urutan (angka kecil tampil lebih dulu)'),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Aktif'),
                value: _isActive,
                onChanged: (v) => setState(() => _isActive = v),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                )
              : const Text('Simpan'),
        ),
      ],
    );
  }
}
