import 'package:flutter/material.dart';
import '../models/plant_model.dart';
import '../services/api_service.dart';
import 'plant_detail_screen.dart';
import 'package:connectivity_plus/connectivity_plus.dart';


class PlantListScreen extends StatefulWidget {
  const PlantListScreen({Key? key}) : super(key: key);

  @override
  State<PlantListScreen> createState() => _PlantListScreenState();
}

class _PlantListScreenState extends State<PlantListScreen> {
  late Future<List<Plant>> _plantsFuture;
  final ApiService _apiService = ApiService(); // Using the service class

  @override
  void initState() {
    super.initState();
    _plantsFuture = _apiService.fetchPlants(); // Call API via service
      Connectivity().onConnectivityChanged.listen((status) {
    if (status != ConnectivityResult.none) {
      setState(() {
        _plantsFuture = _apiService.fetchPlants(); // refresh
      });
    }
  });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Medicinal Plants"),
        centerTitle: true,
        backgroundColor: Colors.green.shade700,
      ),
      body: FutureBuilder<List<Plant>>(
        future: _plantsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                "No plants available",
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          final plants = snapshot.data!;
          return ListView.builder(
            itemCount: plants.length,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            itemBuilder: (context, index) {
              final plant = plants[index];
              return Card(
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8.0),
                    child: Image.network(
                      plant.imageUrl,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.error, size: 50, color: Colors.red),
                    ),
                  ),
                  title: Text(
                    plant.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plant.botanicalName,
                        style: const TextStyle(
                          fontStyle: FontStyle.italic,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          if (plant.audioUrl.isNotEmpty)
                            const Icon(Icons.audiotrack, size: 18, color: Colors.blue),
                          const SizedBox(width: 4),
                          if (plant.videoUrl.isNotEmpty)
                            const Icon(Icons.videocam, size: 18, color: Colors.red),
                          const SizedBox(width: 4),
                          if (plant.modelUrl.isNotEmpty)
                            const Icon(Icons.threed_rotation, size: 18, color: Colors.green),
                        ],
                      ),
                    ],
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PlantDetailScreen(plant: plant),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
