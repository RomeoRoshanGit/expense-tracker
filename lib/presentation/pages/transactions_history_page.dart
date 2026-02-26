import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/transactions/transactions_bloc.dart';
import '../blocs/transactions/transactions_event.dart';
import '../blocs/transactions/transactions_state.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/shimmer_loader.dart';

class TransactionsHistoryPage extends StatelessWidget {
  const TransactionsHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text(
            "Transactions",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          automaticallyImplyLeading: false, 
        ),
        body: BlocBuilder<TransactionsBloc, TransactionsState>(
          builder: (context, state) {
             if (state is TransactionsInitial) {
               context.read<TransactionsBloc>().add(GetAllTransactionsEvent());
               return const Center(child: CircularProgressIndicator());
             }
             if (state is TransactionsLoading) {
               return ListView.builder(
                 padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                 itemCount: 10,
                 itemBuilder: (context, index) => const ShimmerTransactionTile(),
               );
             }
             if (state is TransactionsLoaded) {
               if (state.transactions.isEmpty) {
                 return const Center(child: Text("No transactions found", style: TextStyle(color: Colors.white38)));
               }
               return Padding(
                 padding: const EdgeInsets.symmetric(horizontal: 20.0),
                 child: ListView.builder(
                   itemCount: state.transactions.length,
                   itemBuilder: (context, index) {
                     final tx = state.transactions[index];
                     return TransactionTile(
                       title: tx.note,
                       category: tx.categoryName ?? "General",
                       date: "12th Dec 2026", 
                       amount: tx.amount.toInt().toString(),
                       type: tx.type,
                       iconPath: _getIconForCategory(tx.categoryName),
                       onDelete: () {
                           context.read<TransactionsBloc>().add(DeleteTransactionEvent(tx.id));
                       },
                     );
                   },
                 ),
               );
             }
             return const SizedBox();
          },
        ),
      ),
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
