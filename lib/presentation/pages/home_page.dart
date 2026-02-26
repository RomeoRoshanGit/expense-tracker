import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/home/home_bloc.dart';
import '../blocs/home/home_event.dart';
import '../blocs/home/home_state.dart';
import '../blocs/auth/auth_bloc.dart';
import '../blocs/auth/auth_state.dart';
import '../widgets/summary_card.dart';
import '../widgets/monthly_limit_card.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/shimmer_loader.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    context.read<HomeBloc>().add(GetHomeDataEvent());
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.only(top: 32.0),
          child: RefreshIndicator(
            onRefresh: () async {
              context.read<HomeBloc>().add(GetHomeDataEvent());
            },
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(20.0),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildHeader(),
                      const SizedBox(height: 24),
                      _buildSummaryCards(),
                      const SizedBox(height: 24),
                      _buildMonthlyLimit(),
                      const SizedBox(height: 32),
                      _buildRecentTransactionsHeader(),
                      const SizedBox(height: 16),
                    ]),
                  ),
                ),
                _buildTransactionsList(),
                const SliverToBoxAdapter(child: SizedBox(height: 120)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        String nickname = "User";
        if (state is AuthAuthenticated) {
          nickname = state.nickname ?? "User";
        }
        return Row(
          children: [
            Text(
              "👋 Welcome, $nickname!",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSummaryCards() {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state is HomeLoading) {
           return Row(
            children: [
              Expanded(child: const ShimmerLoader(width: double.infinity, height: 100, borderRadius: 16)),
              const SizedBox(width: 16),
              Expanded(child: const ShimmerLoader(width: double.infinity, height: 100, borderRadius: 16)),
            ],
          );
        }
        if (state is HomeLoaded) {
          return Row(
            children: [
              SummaryCard(
                title: "Total Income",
                amount: state.totalIncome.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},'),
                isIncome: true,
              ),
              const SizedBox(width: 16),
              SummaryCard(
                title: "Total Expense",
                amount: state.totalExpense.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},'),
                isIncome: false,
              ),
            ],
          );
        }
        return const Row(
          children: [
            SummaryCard(title: "Total Income", amount: "0", isIncome: true),
            SizedBox(width: 16),
            SummaryCard(title: "Total Expense", amount: "0", isIncome: false),
          ],
        );
      },
    );
  }

  Widget _buildMonthlyLimit() {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state is HomeLoading) {
           return const ShimmerLoader(width: double.infinity, height: 120, borderRadius: 20);
        }
        if (state is HomeLoaded) {
          return MonthlyLimitCard(
            spent: state.totalExpense,
            limit: state.monthlyLimit,
          );
        }
        return const MonthlyLimitCard(spent: 0, limit: 10000);
      },
    );
  }

  Widget _buildRecentTransactionsHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          "Recent Transactions",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionsList() {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state is HomeLoading) {
          return SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => const ShimmerTransactionTile(),
                childCount: 5,
              ),
            ),
          );
        }
        if (state is HomeLoaded) {
          if (state.recentTransactions.isEmpty) {
            return const SliverToBoxAdapter(
              child: Center(child: Text("No transactions yet", style: TextStyle(color: Colors.white38))),
            );
          }
          return SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final tx = state.recentTransactions[index];
                  return TransactionTile(
                    title: tx.note,
                    category: tx.categoryName ?? "General",
                    date: "12th Dec 2026", // Simplified date for now
                    amount: tx.amount.toInt().toString(),
                    type: tx.type,
                    iconPath: _getIconForCategory(tx.categoryName),
                    onDelete: () {
                        // Implement delete
                    },
                  );
                },
                childCount: state.recentTransactions.length,
              ),
            ),
          );
        }
        return const SliverToBoxAdapter(child: SizedBox());
      },
    );
  }

  String _getIconForCategory(String? category) {
    switch (category?.toLowerCase()) {
      case 'food': return 'assets/icons/grocery.svg';
      case 'bills': return 'assets/icons/electricity.svg';
      case 'water': return 'assets/icons/water.svg';
      default: return 'assets/icons/grocery.svg';
    }
  }
}
