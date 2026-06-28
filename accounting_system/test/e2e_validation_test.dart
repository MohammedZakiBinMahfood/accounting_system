import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:accounting_system/modules/customers/repository/customer_repository.dart';
import 'package:accounting_system/modules/customers/models/customer.dart';
import 'package:accounting_system/modules/transactions/repository/transaction_repository.dart';
import 'package:accounting_system/modules/transactions/models/transaction.dart';
import 'package:accounting_system/modules/reports/repository/report_repository.dart';

void main() {
  late SupabaseClient client;
  late CustomerRepository customerRepo;
  late TransactionRepository transactionRepo;
  late ReportRepository reportRepo;
  final String testEmail = 'test_validation@example.com';
  final String testPassword = 'TestPassword123!';

  setUpAll(() async {
    client = SupabaseClient(
      'https://neeikavmhbwzvvxboent.supabase.co',
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5lZWlrYXZtaGJ3enZ2eGJvZW50Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODI1NTAzNTUsImV4cCI6MjA5ODEyNjM1NX0.xkFe_JU9gQ6j0j6KhGfyyH57S5I4IIKFr5GBBFv7C6Y',
      authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit),
    );
    customerRepo = CustomerRepository(client);
    transactionRepo = TransactionRepository(client);
    reportRepo = ReportRepository(client);
  });

  group('E2E Validation Scenarios', () {
    int? createdCustomerId;
    int? createdTransactionId;

    test('Scenario 1: Login, Verify session, Logout', () async {
      try {
        final res = await client.auth.signUp(email: testEmail, password: testPassword);
        expect(res.user, isNotNull);
      } catch (e) {
        // user might exist
      }
      final loginRes = await client.auth.signInWithPassword(email: testEmail, password: testPassword);
      expect(loginRes.session, isNotNull);
      
      await client.auth.signOut();
      expect(client.auth.currentSession, isNull);
      
      // Re-login for the rest of the tests
      await client.auth.signInWithPassword(email: testEmail, password: testPassword);
    });

    test('Scenario 2: Customer CRUD', () async {
      // Create
      final newCustomer = const Customer(id: 0, name: 'Validation Test Customer', phone: '0501234567');
      final createRes = await customerRepo.create(newCustomer);
      expect(createRes.isSuccess, isTrue);
      createdCustomerId = createRes.data!.id;

      // Read
      final readRes = await customerRepo.getById(createdCustomerId!);
      expect(readRes.isSuccess, isTrue);
      expect(readRes.data!.name, 'Validation Test Customer');

      // Update
      final updateRes = await customerRepo.update(readRes.data!.copyWith(phone: '0509999999'));
      expect(updateRes.isSuccess, isTrue);
      expect(updateRes.data!.phone, '0509999999');

      // Search
      final searchRes = await customerRepo.search('Validation');
      if (searchRes.isFailure) print('Search failed: ${searchRes.failure?.message}');
      expect(searchRes.isSuccess, isTrue);
      expect(searchRes.data!.isNotEmpty, isTrue);
    });

    test('Scenario 3: Transaction CRUD', () async {
      expect(createdCustomerId, isNotNull);

      // Create
      final newTransaction = Transaction(
        id: 0,
        customerId: createdCustomerId!,
        currencyId: 1, // assumes 1 is a valid currency id
        transactionDate: DateTime.now(),
        details: 'Validation Test Transaction',
        price: 1500.0,
        quantity: 1.0,
        total: 1500.0,
      );
      final createRes = await transactionRepo.create(newTransaction);
      if (createRes.isFailure) print('Transaction create failed: ${createRes.failure?.message}');
      expect(createRes.isSuccess, isTrue, reason: createRes.failure?.message);
      createdTransactionId = createRes.data!.id;

      // Edit
      final editRes = await transactionRepo.update(createRes.data!.copyWith(total: 2000.0));
      expect(editRes.isSuccess, isTrue);
      expect(editRes.data!.total, 2000.0);

      // Filter by customer
      final filterCustRes = await transactionRepo.getByCustomerId(createdCustomerId!);
      expect(filterCustRes.isSuccess, isTrue);
      expect(filterCustRes.data!.length, greaterThanOrEqualTo(1));
    });

    test('Scenario 4: Generate Customer Statement', () async {
      expect(createdCustomerId, isNotNull);
      final startDate = DateTime.now().subtract(const Duration(days: 1));
      
      final obRes = await reportRepo.getOpeningBalance(createdCustomerId!, startDate);
      expect(obRes.isSuccess, isTrue);
      
      final transRes = await reportRepo.getStatementTransactions(createdCustomerId!, null, null, '');
      expect(transRes.isSuccess, isTrue);
      expect(transRes.data!.isNotEmpty, isTrue);
    });

    test('Scenario 5: Verify RLS / Unauthorized access', () async {
      // Sign out
      await client.auth.signOut();
      
      // Try to read
      final failReadRes = await customerRepo.getById(createdCustomerId!);
      expect(failReadRes.isFailure, isTrue); // Should fail because no session and RLS blocks anon
      
      // Sign back in to cleanup
      await client.auth.signInWithPassword(email: testEmail, password: testPassword);
    });

    test('Scenario 6: Pagination and Search Performance', () async {
      final pagRes = await customerRepo.getPaginated(1, 10, '');
      expect(pagRes.isSuccess, isTrue);
      expect(pagRes.data!['count'], isNotNull);
      
      final searchPagRes = await transactionRepo.getPaginated(1, 10, 'Validation', null, null, null, null);
      expect(searchPagRes.isSuccess, isTrue);
    });

    test('Cleanup: Delete', () async {
      if (createdTransactionId != null) {
        await transactionRepo.delete(createdTransactionId!);
      }
      if (createdCustomerId != null) {
        await customerRepo.delete(createdCustomerId!);
      }
    });
  });
}
