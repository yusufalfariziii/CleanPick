import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:cleanpick/core/constants/app_constants.dart';
import 'package:cleanpick/core/error/failures.dart';
import 'package:cleanpick/domain/entities/order_entity.dart';
import 'package:cleanpick/domain/entities/payment_checkout.dart';
import 'package:cleanpick/domain/entities/user_entity.dart';
import 'package:cleanpick/domain/repositories/auth_repository.dart';
import 'package:cleanpick/domain/repositories/order_repository.dart';
import 'package:cleanpick/domain/usecases/calculate_order_price.dart';
import 'package:cleanpick/domain/usecases/cancel_order.dart';
import 'package:cleanpick/domain/usecases/create_order.dart';
import 'package:cleanpick/domain/usecases/get_order_detail.dart';
import 'package:cleanpick/domain/usecases/login_usecase.dart';
import 'package:cleanpick/domain/usecases/register_usecase.dart';
import 'package:cleanpick/domain/usecases/search_orders.dart';

class MockAuthRepository extends Mock implements AuthRepository {}
class MockOrderRepository extends Mock implements OrderRepository {}

/// Fake is used for CreateOrder so the test isolates validation without
/// requiring a real database or network dependency.
class FakeOrderRepository implements OrderRepository {
  bool createCalled = false;

  OrderEntity _order(String id) => OrderEntity(
        id: id,
        wasteType: WasteType.organik,
        weightKg: 10,
        address: 'Jl. Contoh No. 10',
        pickupDate: DateTime(2026, 11, 26),
        vehicleType: VehicleType.motorRoda3,
        baseFee: 25000,
        distanceFee: 0,
        weightFee: 20000,
        totalPrice: 45000,
        status: OrderStatus.menunggu,
        paymentStatus: PaymentStatus.belumBayar,
        createdAt: DateTime(2026, 11, 25),
      );

  @override
  Future<OrderEntity> createOrderWithDetails({
    required WasteType wasteType,
    required double weightKg,
    required String address,
    required DateTime pickupDate,
    required VehicleType vehicleType,
    String? note,
    String? photoPath,
    double? latitude,
    double? longitude,
    PaymentMethod paymentMethod = PaymentMethod.codTunai,
    double distanceKm = 0,
    List<WasteType>? wasteTypes,
    String? customerId,
    String? customerName,
  }) async {
    createCalled = true;
    return _order('CP-TEST-001');
  }

  @override
  Future<OrderEntity> createOrder({
    required WasteType wasteType,
    required double weightKg,
    required String address,
    required DateTime pickupDate,
    required VehicleType vehicleType,
    String? note,
  }) => createOrderWithDetails(
        wasteType: wasteType,
        weightKg: weightKg,
        address: address,
        pickupDate: pickupDate,
        vehicleType: vehicleType,
        note: note,
      );

  @override
  Future<List<OrderEntity>> getOrders() => throw UnimplementedError();
  @override
  Future<OrderEntity> getOrderDetail(String orderId) => throw UnimplementedError();
  @override
  Future<OrderEntity> cancelOrder(String orderId) => throw UnimplementedError();
  @override
  Future<OrderEntity> assignOrder({required String orderId, required String officerName}) => throw UnimplementedError();
  @override
  Future<OrderEntity> completeOrder(String orderId) => throw UnimplementedError();
  @override
  Future<OrderEntity> payOrder(String orderId) => throw UnimplementedError();
}

OrderEntity sampleOrder({
  String id = 'CP-001',
  OrderStatus status = OrderStatus.selesai,
}) => OrderEntity(
      id: id,
      wasteType: WasteType.organik,
      weightKg: 10,
      address: 'Jl. Contoh No. 10',
      pickupDate: DateTime(2026, 11, 20),
      vehicleType: VehicleType.motorRoda3,
      baseFee: 25000,
      distanceFee: 3000,
      weightFee: 20000,
      totalPrice: 48000,
      status: status,
      paymentStatus: PaymentStatus.belumBayar,
      createdAt: DateTime(2026, 11, 19),
    );

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  late MockAuthRepository authRepository;
  late MockOrderRepository orderRepository;

  setUp(() {
    authRepository = MockAuthRepository();
    orderRepository = MockOrderRepository();
  });

  group('1. Login', () {
    test('valid credentials return user', () async {
      final user = const UserEntity(
        id: 'U1', name: 'Yusuf', email: 'yusuf@mail.com', phone: '08123456789', address: 'Malang',
      );
      when(() => authRepository.login(email: 'yusuf@mail.com', password: 'secret123'))
          .thenAnswer((_) async => user);
      final result = await LoginUseCase(authRepository)(email: 'yusuf@mail.com', password: 'secret123');
      expect(result, user);
      verify(() => authRepository.login(email: 'yusuf@mail.com', password: 'secret123')).called(1);
    });

    test('invalid email is rejected before repository call', () async {
      expect(
        () => LoginUseCase(authRepository)(email: 'not-email', password: 'secret123'),
        throwsA(isA<ValidationFailure>()),
      );
      verifyNever(() => authRepository.login(email: any(named: 'email'), password: any(named: 'password')));
    });
  });

  group('2. Register', () {
    test('valid customer data is registered', () async {
      final user = const UserEntity(
        id: 'U2', name: 'Yusuf Al Farizi', email: 'yusuf@mail.com', phone: '08123456789', address: 'Malang',
      );
      when(() => authRepository.register(
            name: 'Yusuf Al Farizi', email: 'yusuf@mail.com', phone: '08123456789',
            address: 'Malang', password: 'secret123',
          )).thenAnswer((_) async => user);
      final result = await RegisterUseCase(authRepository)(
        name: 'Yusuf Al Farizi', email: 'yusuf@mail.com', phone: '08123456789',
        address: 'Malang', password: 'secret123', confirmPassword: 'secret123',
      );
      expect(result, user);
      verify(() => authRepository.register(
            name: 'Yusuf Al Farizi', email: 'yusuf@mail.com', phone: '08123456789',
            address: 'Malang', password: 'secret123',
          )).called(1);
    });

    test('mismatched password is rejected', () async {
      expect(
        () => RegisterUseCase(authRepository)(
          name: 'Yusuf', email: 'yusuf@mail.com', phone: '08123456789', address: 'Malang',
          password: 'secret123', confirmPassword: 'different',
        ),
        throwsA(isA<ValidationFailure>()),
      );
      verifyNever(() => authRepository.register(
            name: any(named: 'name'), email: any(named: 'email'), phone: any(named: 'phone'),
            address: any(named: 'address'), password: any(named: 'password'),
          ));
    });
  });

  group('3. Forgot Password', () {
    test('valid email triggers reset request', () async {
      when(() => authRepository.resetPassword(email: 'yusuf@mail.com')).thenAnswer((_) async {});
      await ResetPasswordUseCase(authRepository)(email: 'yusuf@mail.com');
      verify(() => authRepository.resetPassword(email: 'yusuf@mail.com')).called(1);
    });

    test('empty email is rejected', () async {
      expect(
        () => ResetPasswordUseCase(authRepository)(email: '   '),
        throwsA(isA<ValidationFailure>()),
      );
      verifyNever(() => authRepository.resetPassword(email: any(named: 'email')));
    });
  });

  group('4. Create Order', () {
    late FakeOrderRepository fakeRepository;
    late CreateOrder usecase;

    setUp(() {
      fakeRepository = FakeOrderRepository();
      usecase = CreateOrder(fakeRepository);
    });

    test('valid order reaches repository', () async {
      final result = await usecase(
        wasteType: WasteType.organik, weightKg: 10, address: 'Malang',
        pickupDate: DateTime(2026, 11, 26), vehicleType: VehicleType.motorRoda3,
      );
      expect(result.id, 'CP-TEST-001');
      expect(fakeRepository.createCalled, isTrue);
    });

    test('missing waste type is rejected', () async {
      expect(
        () => usecase(
          wasteType: null, weightKg: 10, address: 'Malang',
          pickupDate: DateTime(2026, 11, 26), vehicleType: VehicleType.motorRoda3,
        ),
        throwsA(isA<ValidationFailure>()),
      );
      expect(fakeRepository.createCalled, isFalse);
    });
  });

  group('5. Price Preview / Order Confirmation', () {
    const usecase = CalculateOrderPrice();

    test('valid weight calculates total price', () {
      final result = usecase(
        weightKg: 10, wasteType: WasteType.organik,
        vehicleType: VehicleType.motorRoda3, distanceKm: 2,
      );
      expect(result.weightFee, 20000);
      expect(result.distanceFee, 6000);
      expect(result.total, result.baseFee + result.weightFee + result.distanceFee);
    });

    test('weight above vehicle capacity is rejected', () {
      expect(
        () => usecase(weightKg: 101, wasteType: WasteType.organik),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });

  group('6. Order Detail', () {
    test('valid order id returns detail', () async {
      final order = sampleOrder();
      when(() => orderRepository.getOrderDetail('CP-001')).thenAnswer((_) async => order);
      final result = await GetOrderDetail(orderRepository)('CP-001');
      expect(result, order);
      verify(() => orderRepository.getOrderDetail('CP-001')).called(1);
    });

    test('empty order id is rejected', () async {
      expect(() => GetOrderDetail(orderRepository)('  '), throwsA(isA<ValidationFailure>()));
      verifyNever(() => orderRepository.getOrderDetail(any()));
    });
  });

  group('7. Cancel Order', () {
    test('valid order id calls repository cancellation', () async {
      final order = sampleOrder(status: OrderStatus.dibatalkan);
      when(() => orderRepository.cancelOrder('CP-001')).thenAnswer((_) async => order);
      final result = await CancelOrder(orderRepository)('CP-001');
      expect(result.status, OrderStatus.dibatalkan);
      verify(() => orderRepository.cancelOrder('CP-001')).called(1);
    });

    test('empty order id is rejected', () async {
      expect(() => CancelOrder(orderRepository)(''), throwsA(isA<ValidationFailure>()));
      verifyNever(() => orderRepository.cancelOrder(any()));
    });
  });

  group('8. Search Riwayat Pesanan', () {
    const usecase = SearchOrders();
    final orders = [
      sampleOrder(id: 'CP-ORG'),
      sampleOrder(id: 'CP-B3').copyWith(),
    ];

    test('empty query returns all orders', () {
      final result = usecase(orders: orders, query: '   ');
      expect(result, hasLength(2));
    });

    test('matching waste type returns matching order', () {
      final result = usecase(orders: orders, query: 'organik');
      expect(result.map((e) => e.id), contains('CP-ORG'));
    });

    test('non-matching query returns empty list', () {
      final result = usecase(orders: orders, query: 'xyz123');
      expect(result, isEmpty);
    });

    test('date query matches supported date format', () {
      final result = usecase(orders: orders, query: '20/11/2026');
      expect(result, isNotEmpty);
    });
  });
}
