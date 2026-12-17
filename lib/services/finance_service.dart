import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/transaction.dart';
import '../models/category.dart';
import '../models/budget.dart';
import '../models/savings_goal.dart';

class FinanceService {
  final SupabaseClient _client = Supabase.instance.client;

  String get userId {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw StateError('Uporabnik ni prijavljen.');
    }

    return user.id;
  }

  // ==========================================
  // KATEGORIJE
  // ==========================================

  Future<List<FinanceCategory>> getCategories() async {
    final data = await _client
        .from('kategorija')
        .select()
        .eq('uporabnik_id', userId)
        .order('naziv');

    return data.map((item) => FinanceCategory.fromJson(item)).toList();
  }

  // ==========================================
  // TRANSAKCIJE
  // ==========================================

  Future<List<FinanceTransaction>> getTransactions() async {
    final data = await _client
        .from('transakcija')
        .select()
        .eq('uporabnik_id', userId)
        .order('datum', ascending: false);

    return data.map((item) => FinanceTransaction.fromJson(item)).toList();
  }

  Future<void> saveTransaction(
    String description,
    double amount,
    String type,
    String categoryId,
    DateTime date,
    String? existingId,
  ) async {
    final data = {
      'uporabnik_id': userId,
      'kategorija_id': categoryId,
      'znesek': amount,
      'vrsta': type,
      'opis': description,
      'datum': date.toIso8601String().split('T').first,
    };

    if (existingId == null) {
      await _client.from('transakcija').insert(data);
    } else {
      await _client
          .from('transakcija')
          .update(data)
          .eq('id', existingId)
          .eq('uporabnik_id', userId);
    }
  }

  Future<void> deleteTransaction(String id) async {
    await _client
        .from('transakcija')
        .delete()
        .eq('id', id)
        .eq('uporabnik_id', userId);
  }

  // ==========================================
  // PRORAČUNI
  // ==========================================

  Future<List<Budget>> getBudgets() async {
    final data = await _client
        .from('proracun')
        .select()
        .eq('uporabnik_id', userId);

    return data.map((item) => Budget.fromJson(item)).toList();
  }

  Future<void> saveBudget(
    String categoryId,
    double limit,
    String? existingId,
  ) async {
    final now = DateTime.now();

    final data = {
      'uporabnik_id': userId,
      'kategorija_id': categoryId,
      'mesec': now.month,
      'leto': now.year,
      'omejitev': limit,
    };

    if (existingId == null) {
      await _client.from('proracun').insert(data);
    } else {
      await _client
          .from('proracun')
          .update(data)
          .eq('id', existingId)
          .eq('uporabnik_id', userId);
    }
  }

  Future<void> deleteBudget(String id) async {
    await _client
        .from('proracun')
        .delete()
        .eq('id', id)
        .eq('uporabnik_id', userId);
  }

  // ==========================================
  // VARČEVALNI CILJI
  // ==========================================

  Future<List<SavingsGoal>> getGoals() async {
    final data = await _client
        .from('varcevalni_cilj')
        .select()
        .eq('uporabnik_id', userId)
        .order('created_at');

    return data.map((item) => SavingsGoal.fromJson(item)).toList();
  }

  Future<void> saveGoal(
    String name,
    double target,
    double saved,
    String? existingId,
  ) async {
    final data = {
      'uporabnik_id': userId,
      'naziv': name,
      'ciljni_znesek': target,
      'privarcevani_znesek': saved,
    };

    if (existingId == null) {
      await _client.from('varcevalni_cilj').insert(data);
    } else {
      await _client
          .from('varcevalni_cilj')
          .update(data)
          .eq('id', existingId)
          .eq('uporabnik_id', userId);
    }
  }

  Future<void> deleteGoal(String id) async {
    await _client
        .from('varcevalni_cilj')
        .delete()
        .eq('id', id)
        .eq('uporabnik_id', userId);
  }
}
