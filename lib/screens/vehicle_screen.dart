import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/palette.dart';

class MultiVehicleScreen extends StatefulWidget {
  final List<VehicleInfo> vehicles;
  final String selectedId;
  final ValueChanged<String> onSelect;
  final ValueChanged<VehicleInfo> onAdd;
  final ValueChanged<VehicleInfo> onUpdate;
  final ValueChanged<String> onDelete;

  const MultiVehicleScreen({
    super.key,
    required this.vehicles,
    required this.selectedId,
    required this.onSelect,
    required this.onAdd,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<MultiVehicleScreen> createState() => _MultiVehicleScreenState();
}

class _MultiVehicleScreenState extends State<MultiVehicleScreen> {
  void _openVehicleModal({VehicleInfo? existingVehicle}) {
    final isEditing = existingVehicle != null;
    final modelCtrl = TextEditingController(text: isEditing ? existingVehicle.model : '');
    final plateCtrl = TextEditingController(text: isEditing ? existingVehicle.plateNumber : '');
    double seats = isEditing ? existingVehicle.availableSeats.toDouble() : 4.0;
    int boosters = isEditing ? existingVehicle.boosterSeatsAvailable : 2;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(context).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(isEditing ? 'Modifier le véhicule' : 'Ajouter un véhicule', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(controller: modelCtrl, decoration: const InputDecoration(labelText: 'Modèle (ex. VW ID. Buzz)', border: OutlineInputBorder())),
              const SizedBox(height: 8),
              TextField(controller: plateCtrl, decoration: const InputDecoration(labelText: 'Plaque (ex. VD 482 190)', border: OutlineInputBorder())),
              const SizedBox(height: 16),
              const Text('Places passagers disponibles :', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              Row(
                children: [
                  const Icon(Icons.airline_seat_recline_normal, color: Palette.brandAccent),
                  Expanded(
                    child: Slider(
                      value: seats,
                      min: 1,
                      max: 8,
                      divisions: 7,
                      activeColor: Palette.brandAccent,
                      label: '${seats.toInt()} places',
                      onChanged: (val) {
                        setModalState(() {
                          seats = val;
                          if (boosters > seats.toInt()) boosters = seats.toInt();
                        });
                      },
                    ),
                  ),
                  Text('${seats.toInt()}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: Palette.brandAccent)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Réhausseurs disponibles :', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        color: Palette.warningOrange,
                        onPressed: boosters > 0 ? () => setModalState(() => boosters--) : null,
                      ),
                      Text('$boosters', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        color: Palette.warningOrange,
                        onPressed: boosters < seats.toInt() ? () => setModalState(() => boosters++) : null,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Palette.brandPrimary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () {
                  if (modelCtrl.text.trim().isEmpty) return;
                  final vId = isEditing ? existingVehicle.id : 'v_${DateTime.now().millisecondsSinceEpoch}';
                  final updatedV = VehicleInfo(
                    id: vId,
                    model: modelCtrl.text.trim(),
                    plateNumber: plateCtrl.text.trim(),
                    availableSeats: seats.toInt(),
                    boosterSeatsAvailable: boosters,
                    babySeatsAvailable: 0,
                  );
                  if (isEditing) {
                    widget.onUpdate(updatedV);
                  } else {
                    widget.onAdd(updatedV);
                  }
                  Navigator.pop(context);
                  setState(() {});
                },
                child: Text(isEditing ? 'Enregistrer les modifications' : 'Enregistrer ce véhicule'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes Véhicules')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Palette.brandAccent,
        foregroundColor: Colors.white,
        onPressed: () => _openVehicleModal(),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter un véhicule'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: widget.vehicles.map((v) {
          final isSelected = v.id == widget.selectedId;
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: isSelected ? Palette.brandPrimary : const Color(0xFFE2E8F0),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: isSelected ? Palette.brandPrimary : Colors.grey.shade200,
                child: Icon(Icons.directions_car, color: isSelected ? Colors.white : Colors.grey.shade700),
              ),
              title: Text(v.model, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${v.plateNumber}\n${v.availableSeats} places libres • ${v.boosterSeatsAvailable} réhausseur(s)'),
              isThreeLine: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, color: Palette.brandPrimary),
                    tooltip: 'Modifier',
                    onPressed: () => _openVehicleModal(existingVehicle: v),
                  ),
                  if (widget.vehicles.length > 1)
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Palette.alertCoral),
                      onPressed: () => widget.onDelete(v.id),
                    ),
                ],
              ),
              onTap: () => widget.onSelect(v.id),
            ),
          );
        }).toList(),
      ),
    );
  }
}