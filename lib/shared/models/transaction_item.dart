import 'enums.dart';
import 'profile.dart';

class TransactionItem {
  const TransactionItem({
    required this.id,
    required this.type,
    required this.category,
    required this.amount,
    required this.txnDate,
    required this.createdBy,
    required this.createdAt,
    this.amountOnline = 0,
    this.amountCash = 0,
    this.note,
    this.receiptUrl,
    this.projectId,
    this.isEmployeeExpense = false,
    this.employeeExpenseSettled = false,
    this.employeeChargeCompany = false,
    this.spentBy,
    this.creator,
    this.spender,
  });

  final String id;
  final TxnType type;
  final TxnCategory category;
  final double amount;
  final double amountOnline;
  final double amountCash;
  final DateTime txnDate;
  final String? note;
  final String? receiptUrl;
  final String? projectId;
  final bool isEmployeeExpense;
  final bool employeeExpenseSettled;
  /// When settled: true = hit company income/expense; false = personal only.
  final bool employeeChargeCompany;
  final String? spentBy;
  final String createdBy;
  final DateTime createdAt;
  final Profile? creator;
  final Profile? spender;

  String get creatorName => creator?.name ?? 'Unknown';

  String get spenderName =>
      spender?.name ?? creatorName;

  /// Company Home / Analytics / project totals only when not employee, or
  /// settled with "from company".
  bool get countsInCompanyBooks {
    if (!isEmployeeExpense) return true;
    return employeeExpenseSettled && employeeChargeCompany;
  }

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    Profile? creator;
    final rawCreator = json['profiles'] ?? json['creator'];
    if (rawCreator is Map<String, dynamic>) {
      creator = Profile.fromJson(rawCreator);
    }

    Profile? spender;
    final rawSpender = json['spent_by_profile'] ?? json['spender'];
    if (rawSpender is Map<String, dynamic>) {
      spender = Profile.fromJson(rawSpender);
    }

    final amount = (json['amount'] as num).toDouble();
    final onlineRaw = json['amount_online'];
    final cashRaw = json['amount_cash'];
    final amountOnline = onlineRaw is num
        ? onlineRaw.toDouble()
        : amount;
    final amountCash = cashRaw is num ? cashRaw.toDouble() : 0.0;

    return TransactionItem(
      id: json['id'] as String,
      type: TxnType.fromString(json['type'] as String),
      category: TxnCategory.fromString(json['category'] as String),
      amount: amount,
      amountOnline: amountOnline,
      amountCash: amountCash,
      txnDate: DateTime.parse(json['txn_date'] as String),
      note: json['note'] as String?,
      receiptUrl: json['receipt_url'] as String?,
      projectId: json['project_id'] as String?,
      isEmployeeExpense: json['is_employee_expense'] as bool? ?? false,
      employeeExpenseSettled: json['employee_expense_settled'] as bool? ?? false,
      employeeChargeCompany: json['employee_charge_company'] as bool? ?? false,
      spentBy: json['spent_by'] as String?,
      createdBy: json['created_by'] as String,
      createdAt: DateTime.parse(
        json['created_at'] as String? ?? DateTime.now().toIso8601String(),
      ),
      creator: creator,
      spender: spender,
    );
  }

  Map<String, dynamic> toInsertJson() => {
        'type': type.value,
        'category': category.value,
        'amount': amount,
        'amount_online': amountOnline,
        'amount_cash': amountCash,
        'txn_date': txnDate.toIso8601String().split('T').first,
        if (note != null && note!.isNotEmpty) 'note': note,
        if (receiptUrl != null && receiptUrl!.isNotEmpty)
          'receipt_url': receiptUrl,
        if (projectId != null) 'project_id': projectId,
        'is_employee_expense': isEmployeeExpense,
        'employee_expense_settled':
            isEmployeeExpense ? employeeExpenseSettled : false,
        'employee_charge_company': isEmployeeExpense &&
                employeeExpenseSettled &&
                employeeChargeCompany
            ? true
            : false,
        if (isEmployeeExpense && spentBy != null) 'spent_by': spentBy,
        if (!isEmployeeExpense) 'spent_by': null,
        'created_by': createdBy,
      };

  TransactionItem copyWith({
    double? amount,
    double? amountOnline,
    double? amountCash,
    bool? isEmployeeExpense,
    bool? employeeExpenseSettled,
    bool? employeeChargeCompany,
    String? spentBy,
    bool clearSpentBy = false,
    Profile? spender,
  }) {
    return TransactionItem(
      id: id,
      type: type,
      category: category,
      amount: amount ?? this.amount,
      amountOnline: amountOnline ?? this.amountOnline,
      amountCash: amountCash ?? this.amountCash,
      txnDate: txnDate,
      note: note,
      receiptUrl: receiptUrl,
      projectId: projectId,
      isEmployeeExpense: isEmployeeExpense ?? this.isEmployeeExpense,
      employeeExpenseSettled:
          employeeExpenseSettled ?? this.employeeExpenseSettled,
      employeeChargeCompany:
          employeeChargeCompany ?? this.employeeChargeCompany,
      spentBy: clearSpentBy ? null : (spentBy ?? this.spentBy),
      createdBy: createdBy,
      createdAt: createdAt,
      creator: creator,
      spender: spender ?? this.spender,
    );
  }
}
