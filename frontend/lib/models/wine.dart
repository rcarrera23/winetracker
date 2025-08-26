import 'package:flutter/material.dart';

class Wine {
  final String id;
  final String name;
  final String? description;
  final double price;
  final int stockQuantity; // Cambiado de 'stock' a 'stockQuantity' para coincidir con el backend
  final String? category;
  final String? variety;
  final String? region;
  final String? country; // Agregado campo country
  final int? year;
  final String? winery;
  final double? alcoholContent;
  final double? rating;
  final String? sku;
  final String? barcode;
  final DateTime createdAt;
  final DateTime updatedAt;

  Wine({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    required this.stockQuantity, // Cambiado de 'stock' a 'stockQuantity'
    this.category,
    this.variety,
    this.region,
    this.country, // Agregado campo country
    this.year,
    this.winery,
    this.alcoholContent,
    this.rating,
    this.sku,
    this.barcode,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Wine.fromJson(Map<String, dynamic> json) {
    return Wine(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      price: (json['price'] ?? 0.0).toDouble(),
      stockQuantity: json['stock_quantity'] ?? 0,
      category: json['category_name'],
      variety: json['grape_variety'],
      region: json['region'],
      country: json['country'],
      year: json['vintage'],
      winery: json['winery'],
      alcoholContent: json['alcohol_content'] != null 
        ? (json['alcohol_content'] as num).toDouble() 
        : null,
      rating: json['rating'] != null 
        ? (json['rating'] as num).toDouble() 
        : null,
      sku: json['sku'],
      barcode: json['barcode'],
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updated_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'stock_quantity': stockQuantity, // Cambiado para coincidir con el backend
      'category_name': category,
      'grape_variety': variety,
      'region': region,
      'country': country, // Agregado campo country
      'vintage': year,
      'winery': winery,
      'alcohol_content': alcoholContent,
      'rating': rating,
      'sku': sku,
      'barcode': barcode,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
} 