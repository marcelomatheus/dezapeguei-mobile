import '../../../../core/network/dio_client.dart';
import '../../domain/models/sale_model.dart';

class SalesRepository {
  final DioClient _dioClient;

  SalesRepository(this._dioClient);

  Future<SaleModel> createSale(Map<String, dynamic> saleData) async {
    try {
      final response = await _dioClient.post('/sales', data: saleData);
      return SaleModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to create sale: $e');
    }
  }

  Future<List<SaleModel>> getSales({
    String? buyerId,
    String? offerId,
    String? status,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (buyerId != null) queryParams['buyerId'] = buyerId;
      if (offerId != null) queryParams['offerId'] = offerId;
      if (status != null) queryParams['status'] = status;

      final response = await _dioClient.get(
        '/sales',
        queryParameters: queryParams,
      );

      return (response.data as List)
          .map((sale) => SaleModel.fromJson(sale))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch sales: $e');
    }
  }

  Future<SaleModel> getSaleById(String id) async {
    try {
      final response = await _dioClient.get('/sales/$id');
      return SaleModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to fetch sale: $e');
    }
  }

  Future<SaleModel> updateSale(String id, Map<String, dynamic> saleData) async {
    try {
      final response = await _dioClient.patch('/sales/$id', data: saleData);
      return SaleModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to update sale: $e');
    }
  }

  Future<SaleModel> deleteSale(String id) async {
    try {
      final response = await _dioClient.delete('/sales/$id');
      return SaleModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to delete sale: $e');
    }
  }
}
