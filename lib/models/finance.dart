import 'dart:convert' show base64Decode;

import 'calendar_entry.dart';

const financeCurrencies = [
  'GBP',
  'USD',
  'EUR',
  'AUD',
  'CAD',
  'HUF',
  'CZK',
  'CNY'
];

enum FinanceKind { expense, income, transfer }

enum FinanceAccountType { cash, bank, card }

class FinanceAccount {
  const FinanceAccount(this.id, this.name, this.type, {this.opening = 0});

  final String id;
  final String name;
  final FinanceAccountType type;
  final int opening;

  Map<String, Object> toJson() => {
        'id': id,
        'name': name,
        'type': type.name,
        'opening': opening,
      };

  factory FinanceAccount.fromJson(Object? value) {
    if (value is! Map<String, dynamic> ||
        value['id'] is! String ||
        (value['id'] as String).isEmpty ||
        value['name'] is! String ||
        value['opening'] is! int ||
        (value['opening'] as int).abs() > 99999999999) {
      throw const FormatException('Invalid finance account.');
    }
    final type =
        FinanceAccountType.values.where((item) => item.name == value['type']);
    if (type.isEmpty) {
      throw const FormatException('Invalid finance account type.');
    }
    return FinanceAccount(
        value['id'] as String, value['name'] as String, type.first,
        opening: value['opening'] as int);
  }
}

class FinanceCategory {
  const FinanceCategory(this.kind, this.name, {this.hidden = false});

  final FinanceKind kind;
  final String name;
  final bool hidden;

  String get key => '${kind.name}:${financeCategoryKey(name)}';

  Map<String, Object> toJson() => {
        'kind': kind.name,
        'name': name,
        'hidden': hidden,
      };

  factory FinanceCategory.fromJson(Object? value) {
    if (value is! Map<String, dynamic> ||
        (value['kind'] != 'income' && value['kind'] != 'expense') ||
        value['name'] is! String ||
        (value['name'] as String).trim().isEmpty ||
        value['hidden'] is! bool) {
      throw const FormatException('Invalid finance category.');
    }
    return FinanceCategory(FinanceKind.values.byName(value['kind'] as String),
        value['name'] as String,
        hidden: value['hidden'] as bool);
  }
}

enum FinanceSchedule { once, monthly, instalments }

/// A finite series of dated records. Split payments retain the exact total.
List<FinanceTransaction> financeSchedule(
    FinanceTransaction entry, FinanceSchedule schedule, int count) {
  if (schedule == FinanceSchedule.once) return [entry];
  return List.generate(count, (index) {
    final month = DateTime(entry.date.year, entry.date.month + index);
    final days = DateTime(month.year, month.month + 1, 0).day;
    final date =
        DateTime(month.year, month.month, entry.date.day.clamp(1, days));
    final amount = schedule == FinanceSchedule.instalments
        ? entry.amount ~/ count + (index < entry.amount % count ? 1 : 0)
        : entry.amount;
    return index == 0
        ? entry.copyWith(amount: amount)
        : entry.copyWith(
            id: '${entry.id}-$index',
            date: date,
            amount: amount,
            favourite: false,
            clearReceipt: true,
          );
  });
}

String financeCategoryKey(String category) => category.trim().toLowerCase();

DateTime financeMonth(DateTime date) => DateTime(date.year, date.month);

int? parseFinanceAmount(String input) {
  final parts =
      RegExp(r'^([0-9]{1,9})(?:[.,]([0-9]{1,2}))?$').firstMatch(input.trim());
  if (parts == null) return null;
  final minor =
      int.parse(parts[1]!) * 100 + int.parse((parts[2] ?? '').padRight(2, '0'));
  return minor > 0 ? minor : null;
}

String financeAmountInput(int minor) =>
    '${minor ~/ 100}.${(minor % 100).toString().padLeft(2, '0')}';

class FinanceTransaction {
  const FinanceTransaction({
    required this.id,
    required this.kind,
    required this.date,
    required this.amount,
    required this.category,
    required this.note,
    this.account = 'cash',
    this.destination,
    this.minute,
    this.tags = const [],
    this.description = '',
    this.favourite = false,
    this.receipt,
  });

  final String id;
  final FinanceKind kind;
  final DateTime date;
  final int amount;
  final String category;
  final String note;
  final String account;
  final String? destination;
  final int? minute;
  final List<String> tags;
  final String description;
  final bool favourite;
  final String? receipt;

  FinanceTransaction copyWith({
    String? id,
    DateTime? date,
    int? amount,
    String? category,
    bool? favourite,
    bool clearReceipt = false,
  }) =>
      FinanceTransaction(
        id: id ?? this.id,
        kind: kind,
        date: date ?? this.date,
        amount: amount ?? this.amount,
        category: category ?? this.category,
        note: note,
        account: account,
        destination: destination,
        minute: minute,
        tags: tags,
        description: description,
        favourite: favourite ?? this.favourite,
        receipt: clearReceipt ? null : receipt,
      );

  Map<String, Object> toJson() => {
        'id': id,
        'kind': kind.name,
        'date': calendarDateText(date),
        'amount': amount,
        'category': category,
        'note': note,
        'account': account,
        if (destination != null) 'destination': destination!,
        if (minute != null) 'minute': minute!,
        if (tags.isNotEmpty) 'tags': tags,
        if (description.isNotEmpty) 'description': description,
        if (favourite) 'favourite': true,
        if (receipt != null) 'receipt': receipt!,
      };

  factory FinanceTransaction.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Invalid finance transaction.');
    }
    final id = value['id'];
    final kind = value['kind'];
    final date = parseCalendarDate(value['date']);
    final amount = value['amount'];
    final category = value['category'];
    final note = value['note'];
    final account = value['account'] ?? 'cash';
    final destination = value['destination'];
    final minute = value['minute'];
    final tags = value['tags'] ?? const <String>[];
    final description = value['description'] ?? '';
    final favourite = value['favourite'] ?? false;
    final receipt = value['receipt'];
    if (id is! String ||
        id.isEmpty ||
        (kind != 'expense' && kind != 'income' && kind != 'transfer') ||
        date == null ||
        !_validAmount(amount) ||
        category is! String ||
        (kind != 'transfer' && category.trim().isEmpty) ||
        note is! String ||
        account is! String ||
        account.isEmpty ||
        (kind == 'transfer' &&
            (destination is! String ||
                destination.isEmpty ||
                destination == account)) ||
        (kind != 'transfer' && destination != null) ||
        (minute != null && (minute is! int || minute < 0 || minute >= 1440)) ||
        tags is! List ||
        tags.any((tag) => tag is! String) ||
        description is! String ||
        favourite is! bool ||
        (receipt != null && (receipt is! String || receipt.length > 200000))) {
      throw const FormatException('Invalid finance transaction.');
    }
    if (receipt is String) base64Decode(receipt);
    return FinanceTransaction(
      id: id,
      kind: FinanceKind.values.byName(kind as String),
      date: date,
      amount: amount as int,
      category: category.trim(),
      note: note,
      account: account,
      destination: destination as String?,
      minute: minute as int?,
      tags: tags.cast<String>().toList(),
      description: description,
      favourite: favourite,
      receipt: receipt as String?,
    );
  }
}

class FinanceBudget {
  const FinanceBudget(
      {required this.month, required this.limit, this.category});

  final DateTime month;
  final int limit;
  final String? category;

  String get key =>
      '${calendarDateText(month)}/${category == null ? '' : financeCategoryKey(category!)}';

  Map<String, Object?> toJson() => {
        'month': calendarDateText(month),
        'limit': limit,
        'category': category,
      };

  factory FinanceBudget.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Invalid finance budget.');
    }
    final month = parseCalendarDate(value['month']);
    final limit = value['limit'];
    final category = value['category'];
    if (month == null ||
        month.day != 1 ||
        !_validAmount(limit) ||
        (category != null &&
            (category is! String || category.trim().isEmpty))) {
      throw const FormatException('Invalid finance budget.');
    }
    return FinanceBudget(
        month: month,
        limit: limit as int,
        category: (category as String?)?.trim());
  }
}

bool _validAmount(Object? value) =>
    value is int && value > 0 && value <= 99999999999;

class FinanceLedger {
  const FinanceLedger({
    required this.currency,
    this.transactions = const [],
    this.budgets = const [],
    this.accounts = defaultAccounts,
    this.categories = const [],
    this.subcategories = false,
  });

  final String currency;
  final List<FinanceTransaction> transactions;
  final List<FinanceBudget> budgets;
  final List<FinanceAccount> accounts;
  final List<FinanceCategory> categories;
  final bool subcategories;

  static const defaultAccounts = [
    FinanceAccount('cash', '', FinanceAccountType.cash),
    FinanceAccount('bank', '', FinanceAccountType.bank),
    FinanceAccount('card', '', FinanceAccountType.card),
  ];

  int netBefore(DateTime end) =>
      accounts.fold(0, (total, account) => total + account.opening) +
      transactions.where((entry) => entry.date.isBefore(end)).fold(
          0,
          (total, entry) =>
              total +
              switch (entry.kind) {
                FinanceKind.income => entry.amount,
                FinanceKind.expense => -entry.amount,
                FinanceKind.transfer => 0,
              });

  int accountBalance(FinanceAccount account, {DateTime? before}) {
    var total = account.opening;
    for (final entry in transactions) {
      if (before != null && !entry.date.isBefore(before)) continue;
      if (entry.account == account.id) {
        total +=
            entry.kind == FinanceKind.income ? entry.amount : -entry.amount;
      } else if (entry.destination == account.id) {
        total += entry.amount;
      }
    }
    return total;
  }

  bool get isEmpty =>
      transactions.isEmpty &&
      budgets.isEmpty &&
      accounts.every((account) => account.opening == 0);

  FinanceLedger copyWith({
    String? currency,
    List<FinanceTransaction>? transactions,
    List<FinanceBudget>? budgets,
    List<FinanceAccount>? accounts,
    List<FinanceCategory>? categories,
    bool? subcategories,
  }) =>
      FinanceLedger(
        currency: currency ?? this.currency,
        transactions: transactions ?? this.transactions,
        budgets: budgets ?? this.budgets,
        accounts: accounts ?? this.accounts,
        categories: categories ?? this.categories,
        subcategories: subcategories ?? this.subcategories,
      );

  Map<String, Object> toJson() => {
        'currency': currency,
        'transactions': transactions.map((item) => item.toJson()).toList(),
        'budgets': budgets.map((item) => item.toJson()).toList(),
        if (!identical(accounts, defaultAccounts))
          'accounts': accounts.map((item) => item.toJson()).toList(),
        if (categories.isNotEmpty)
          'categories': categories.map((item) => item.toJson()).toList(),
        if (subcategories) 'subcategories': true,
      };

  factory FinanceLedger.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Invalid finance data.');
    }
    final currency = value['currency'];
    final records = value['transactions'];
    final budgets = value['budgets'];
    final accounts = value['accounts'];
    final categories = value['categories'] ?? const [];
    final subcategories = value['subcategories'] ?? false;
    if (currency is! String ||
        !financeCurrencies.contains(currency) ||
        records is! List ||
        budgets is! List ||
        (accounts != null && accounts is! List) ||
        categories is! List ||
        subcategories is! bool) {
      throw const FormatException('Invalid finance data.');
    }
    final transactions = records.map(FinanceTransaction.fromJson).toList();
    final limits = budgets.map(FinanceBudget.fromJson).toList();
    final ledgerAccounts =
        (accounts as List?)?.map(FinanceAccount.fromJson).toList() ??
            defaultAccounts;
    final ledgerCategories = categories.map(FinanceCategory.fromJson).toList();
    final accountIds = ledgerAccounts.map((item) => item.id).toSet();
    if (ledgerAccounts.isEmpty ||
        accountIds.length != ledgerAccounts.length ||
        ledgerCategories.map((item) => item.key).toSet().length !=
            ledgerCategories.length ||
        transactions.any((item) =>
            !accountIds.contains(item.account) ||
            (item.destination != null &&
                !accountIds.contains(item.destination)))) {
      throw const FormatException('Invalid finance references.');
    }
    if (transactions.map((entry) => entry.id).toSet().length !=
            transactions.length ||
        limits.map((entry) => entry.key).toSet().length != limits.length) {
      throw const FormatException('Duplicate finance records.');
    }
    return FinanceLedger(
        currency: currency,
        transactions: transactions,
        budgets: limits,
        accounts: ledgerAccounts,
        categories: ledgerCategories,
        subcategories: subcategories);
  }
}

class FinanceMonthSummary {
  FinanceMonthSummary(FinanceLedger ledger, DateTime date)
      : this.fromEntries(ledger.transactions.where((entry) =>
            entry.date.year == date.year && entry.date.month == date.month));

  FinanceMonthSummary.fromEntries(Iterable<FinanceTransaction> entries)
      : transactions = entries.toList()
          ..sort((a, b) {
            final byDate = b.date.compareTo(a.date);
            final byTime = (b.minute ?? 0).compareTo(a.minute ?? 0);
            return byDate != 0
                ? byDate
                : byTime != 0
                    ? byTime
                    : b.id.compareTo(a.id);
          }) {
    for (final entry in transactions) {
      switch (entry.kind) {
        case FinanceKind.income:
          income += entry.amount;
          addTo(earnings, entry);
        case FinanceKind.expense:
          expenses += entry.amount;
          addTo(spending, entry);
        case FinanceKind.transfer:
          break;
      }
    }
  }

  final List<FinanceTransaction> transactions;
  int income = 0;
  int expenses = 0;
  int get balance => income - expenses;
  final spending = <String, ({String name, int amount})>{};
  final earnings = <String, ({String name, int amount})>{};

  static void addTo(
      Map<String, ({String name, int amount})> sums, FinanceTransaction entry) {
    final key = financeCategoryKey(entry.category);
    final previous = sums[key];
    sums[key] = (
      name: previous?.name ?? entry.category,
      amount: (previous?.amount ?? 0) + entry.amount
    );
  }

  int spentOn(String? category) => category == null
      ? expenses
      : spending[financeCategoryKey(category)]?.amount ?? 0;
}
