

import 'package:car_manager/database.dart';
import 'package:flutter/material.dart';

class VehicleSelector extends StatefulWidget {
  const VehicleSelector({super.key, required this.vehicles, required this.selectedVehicleId, required this.onVehicleSelected});

  final List<Car> vehicles;
  final int? selectedVehicleId;
  final void Function(int? vehicleId) onVehicleSelected;

  @override
  State<VehicleSelector> createState() => _VehicleSelectorState();
}

class _VehicleSelectorState extends State<VehicleSelector> {
  late int? selectedVehicleId;

  @override
  void initState() {
    super.initState();
    selectedVehicleId = widget.selectedVehicleId;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.vehicles.isEmpty) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Text(
          'Aucun véhicule enregistré',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
      );
    } else if (selectedVehicleId == null) {
      selectedVehicleId = widget.vehicles.first.id;
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onVehicleSelected(selectedVehicleId));
    }
    return buildVehicleBar(widget.vehicles);
  }
  
  Widget buildVehicleBar(List<Car> vehicles) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        children: [
          // _vehicleChip(null, 'Tous les véhicules', Icons.directions_car_outlined),
          ...vehicles.map((v) => _vehicleChip(v.id, "${v.brand} ${v.model}", Icons.directions_car_rounded)),
        ],
      ),
    );
  }

  void _reload() {
    widget.onVehicleSelected(selectedVehicleId);
  }


  Widget _vehicleChip(int? id, String label, IconData icon) {
    final active = selectedVehicleId == id;
    return GestureDetector(
      onTap: () {
        if (active) return;
        setState(() => selectedVehicleId = id);
        _reload();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color:  active ? const Color.fromARGB(66, 76, 175, 79) : Colors.transparent,
          border: Border.all(color: active ? Colors.lightGreen : Colors.grey),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13,
                color: active ? Colors.lightGreen : Colors.grey.shade500),
            const SizedBox(width: 5),
            Text(label,
                style: TextStyle(
                  fontSize: 12,
                  color: active ? Colors.lightGreen : Colors.grey.shade600,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                )),
          ],
        ),
      ),
    );
  }
}

