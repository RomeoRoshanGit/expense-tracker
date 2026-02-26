import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../blocs/auth/auth_bloc.dart';
import '../blocs/auth/auth_event.dart';
import '../blocs/auth/auth_state.dart';
import '../blocs/home/home_bloc.dart';
import '../blocs/home/home_event.dart';
import '../blocs/sync/sync_bloc.dart';
import '../blocs/sync/sync_event.dart';
import '../blocs/sync/sync_state.dart';
import '../blocs/category/category_bloc.dart';
import '../blocs/category/category_event.dart';
import '../blocs/category/category_state.dart';
import '../../domain/entities/category_entity.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final TextEditingController _budgetController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  double _currentLimit = 0.0;

  @override
  void initState() {
    super.initState();
    _fetchLimit();
    context.read<CategoryBloc>().add(GetCategoriesEvent());
  }

  Future<void> _fetchLimit() async {
    final limit = await context.read<AuthBloc>().saveUserSessionUseCase.repository.getMonthlyLimit();
    if (mounted) {
      setState(() {
        _currentLimit = limit;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Profile & Settings', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionLabel('NICKNAME'),
            const SizedBox(height: 8),
            _buildNicknameSection(),
            const SizedBox(height: 24),
            
            _buildSectionLabel('ALERT LIMIT (₹)'),
            const SizedBox(height: 8),
            _buildAlertLimitSection(),
            const SizedBox(height: 24),

            _buildSectionLabel('CATEGORIES'),
            const SizedBox(height: 8),
            _buildCategorySection(),
            const SizedBox(height: 24),

            _buildSectionLabel('CLOUD SYNC'),
            const SizedBox(height: 8),
            _buildCloudSyncSection(),
            const SizedBox(height: 32),

            _buildLogoutButton(),
            const SizedBox(height: 100), // Space for bottom nav
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2),
    );
  }

  Widget _buildNicknameSection() {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        String name = "User";
        if (state is AuthAuthenticated) {
          name = state.nickname ?? "User";
        }
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF0D0D0D),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
              const Icon(Icons.edit_outlined, color: Colors.white38, size: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAlertLimitSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0D0D0D),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TextField(
                    controller: _budgetController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Amount ( ₹ )',
                      hintStyle: TextStyle(color: Colors.white24),
                      contentPadding: EdgeInsets.symmetric(horizontal: 16),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: _saveLimit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF312ECB),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(60, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Set'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Current Limit: ₹${_currentLimit.toStringAsFixed(0)}',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0D0D0D),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TextField(
                    controller: _categoryController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'New category Name',
                      hintStyle: TextStyle(color: Colors.white24),
                      contentPadding: EdgeInsets.symmetric(horizontal: 16),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: _addCategory,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF312ECB),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(48, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: EdgeInsets.zero,
                ),
                child: const Icon(Icons.add, size: 24),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white12, height: 1),
          BlocBuilder<CategoryBloc, CategoryState>(
            builder: (context, state) {
              if (state is CategoryLoading) return const Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator());
              if (state is CategoryLoaded) {
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: state.categories.length,
                  itemBuilder: (context, index) {
                    final cat = state.categories[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(cat.name, style: const TextStyle(color: Colors.white)),
                      trailing: IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: Colors.red.withValues(alpha: 0.2)),
                          ),
                          child: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                        ),
                        onPressed: () => context.read<CategoryBloc>().add(DeleteCategoryEvent(cat.id)),
                      ),
                    );
                  },
                );
              }
              return const SizedBox();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCloudSyncSection() {
    return BlocBuilder<SyncBloc, SyncState>(
      builder: (context, state) {
        return InkWell(
          onTap: state is SyncLoading ? null : () => context.read<SyncBloc>().add(StartSyncEvent()),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E4F),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Sync To Cloud', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      const Text('Sync and update data to the backend', style: TextStyle(color: Colors.white60, fontSize: 12)),
                      if (state is SyncLoading)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(state.status, style: const TextStyle(color: Colors.blueAccent, fontSize: 10)),
                        ),
                    ],
                  ),
                ),
                const Icon(Icons.cloud_upload_outlined, color: Colors.white, size: 32),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLogoutButton() {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil('/', (route) => false);
        }
      },
      child: OutlinedButton(
        onPressed: () => context.read<AuthBloc>().add(LogoutRequested()),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.white12),
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Log Out', style: TextStyle(color: Colors.redAccent, fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            const Icon(Icons.power_settings_new, color: Colors.redAccent, size: 20),
          ],
        ),
      ),
    );
  }

  void _saveLimit() async {
    final limit = double.tryParse(_budgetController.text) ?? 0.0;
    if (limit > 0) {
      await context.read<AuthBloc>().saveUserSessionUseCase.repository.updateMonthlyLimit(limit);
      _budgetController.clear();
      _fetchLimit();
      if (mounted) {
        context.read<HomeBloc>().add(GetHomeDataEvent());
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Budget limit updated')));
      }
    }
  }

  void _addCategory() {
    if (_categoryController.text.isNotEmpty) {
      final cat = CategoryEntity(
        id: const Uuid().v4(),
        name: _categoryController.text,
        isSynced: false,
        isDeleted: false,
      );
      context.read<CategoryBloc>().add(AddCategoryEvent(cat));
      _categoryController.clear();
    }
  }
}
