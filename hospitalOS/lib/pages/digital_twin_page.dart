import 'package:flutter/material.dart';
import '../widgets/app_navbar.dart';

class DigitalTwinPage extends StatelessWidget {
  const DigitalTwinPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [

          const AppNavbar(),

          Expanded(
            child: Container(
              padding: const EdgeInsets.all(30),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  const Text(
                    "Hospital Digital Twin",
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    "Live Hospital Overview",
                    style: TextStyle(
                      color: Colors.grey,
                    ),
                  ),

                  const SizedBox(height: 30),

                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 3,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,

                      children: const [

                        RoomCard(
                          title: "Emergency",
                          occupancy: "12 Patients",
                          status: "Busy",
                        ),

                        RoomCard(
                          title: "ICU",
                          occupancy: "14 / 20 Beds",
                          status: "Critical",
                        ),

                        RoomCard(
                          title: "Pharmacy",
                          occupancy: "84% Stock",
                          status: "Healthy",
                        ),

                        RoomCard(
                          title: "Ward A",
                          occupancy: "21 Patients",
                          status: "Normal",
                        ),

                        RoomCard(
                          title: "Ward B",
                          occupancy: "18 Patients",
                          status: "Normal",
                        ),

                        RoomCard(
                          title: "Laboratory",
                          occupancy: "43 Tests",
                          status: "Active",
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RoomCard extends StatelessWidget {
  final String title;
  final String occupancy;
  final String status;

  const RoomCard({
    super.key,
    required this.title,
    required this.occupancy,
    required this.status,
  });

  Color getStatusColor() {
    switch (status) {
      case "Critical":
        return Colors.red;

      case "Busy":
        return Colors.orange;

      case "Healthy":
        return Colors.green;

      default:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),

        onTap: () {
          showDialog(
            context: context,

            builder: (_) => AlertDialog(
              title: Text(title),

              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(occupancy),
                  const SizedBox(height: 10),
                  Text("Status: $status"),
                ],
              ),
            ),
          );
        },

        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [

              Icon(
                Icons.apartment,
                size: 50,
                color: getStatusColor(),
              ),

              const SizedBox(height: 20),

              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Text(occupancy),

              const SizedBox(height: 10),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),

                decoration: BoxDecoration(
                  color: getStatusColor().withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Text(
                  status,
                  style: TextStyle(
                    color: getStatusColor(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}