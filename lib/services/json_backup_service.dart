import 'dart:convert';
import '../models/budget.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import 'attachment_service.dart';

class ParsedTransaction {
  final TransactionRecord transaction;
  final List<String> attachmentBases64;

  ParsedTransaction(this.transaction, this.attachmentBases64);
}

class BackupPayload {
  final int schemaVersion;
  final String? walletName;
  final double saldoAwal;
  final List<Category> categories;
  final List<ParsedTransaction> transactions;
  final List<Budget> budgets;

  const BackupPayload({
    required this.schemaVersion,
    this.walletName,
    required this.saldoAwal,
    required this.categories,
    required this.transactions,
    required this.budgets,
  });
}

class JsonBackupService {
  static const schemaVersion = 4;

  static Future<String> export({
    required List<Category> categories,
    required List<TransactionRecord> transactions,
    required double saldoAwal,
    required List<Budget> budgets,
    String? walletName,
  }) async {
    final txList = <Map<String, dynamic>>[];

    for (final t in transactions) {
      final map = t.toMap();
      final b64List = <String>[];
      for (final filePath in t.attachments) {
        final file = await AttachmentService.resolve(filePath);
        if (file != null && await file.exists()) {
          final bytes = await file.readAsBytes();
          final ext = file.path.split('.').last;
          b64List.add('${base64Encode(bytes)}|.$ext');
        }
      }
      map['attachment_bases64'] = b64List;
      txList.add(map);
    }

    final payload = {
      'schema_version': schemaVersion,
      'exported_at': DateTime.now().toIso8601String(),
      'wallet_name': walletName,
      'saldo_awal': saldoAwal,
      'categories': categories.map((c) => c.toMap()).toList(),
      'transactions': txList,
      'budgets': budgets.map((b) => b.toMap()).toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  static Future<BackupPayload> parse(String raw) async {
    final map = jsonDecode(raw) as Map<String, dynamic>;

    final schemaVersion =
        (map['schema_version'] as num?)?.toInt() ?? 1;
    final walletName = map['wallet_name'] as String?;
    final saldoAwal = (map['saldo_awal'] as num?)?.toDouble() ?? 0;

    // Parse categories
    final catRaw = (map['categories'] as List? ?? []);
    final categories = catRaw
        .map((e) => Category.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();

    // Parse transactions
    final txRaw = (map['transactions'] as List? ?? []);
    final parsedList = <ParsedTransaction>[];
    for (final e in txRaw) {
      final txMap = Map<String, dynamic>.from(e as Map);
      List<String> b64List = [];

      if (txMap.containsKey('attachment_bases64')) {
        b64List = (txMap.remove('attachment_bases64') as List).cast<String>();
      } else if (txMap.containsKey('attachment_base64')) {
        final single = txMap.remove('attachment_base64') as String?;
        if (single != null) b64List.add(single);
      }

      final tx = TransactionRecord.fromMap(txMap);
      parsedList.add(ParsedTransaction(tx, b64List));
    }

    // Parse budgets
    final budRaw = (map['budgets'] as List? ?? []);
    final budgets = budRaw
        .map((e) => Budget.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();

    return BackupPayload(
      schemaVersion: schemaVersion,
      walletName: walletName,
      saldoAwal: saldoAwal,
      categories: categories,
      transactions: parsedList,
      budgets: budgets,
    );
  }
}
