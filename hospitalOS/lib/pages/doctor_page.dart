import 'package:flutter/material.dart';

import '../models/doctor.dart';
import '../services/user_service.dart';
import 'doctor_public_profile_page.dart';
import '../widgets/featured_doctors_carousel.dart';

class DoctorsPage extends StatelessWidget {

  const DoctorsPage({
    super.key,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text(
          "Doctors",
        ),
      ),

      body: FutureBuilder<List<Doctor>>(

        future:
            UserService.getDoctors(),

        builder: (context,snapshot) {

          if (!snapshot.hasData) {

            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          final doctors =
              snapshot.data!;

          return ListView(

            children: [

              // Featured Doctor

              const FeaturedDoctorsCarousel(),

              Padding(
                padding: const EdgeInsets.all(12),

                child: TextField(

                  decoration: InputDecoration(

                    hintText: "Search Doctors",

                    prefixIcon:
                        const Icon(Icons.search),

                    border:
                        OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 50,

                child: ListView(

                  scrollDirection:
                      Axis.horizontal,

                  children: const [

                    SizedBox(width: 12),

                    Chip(
                      label: Text("All"),
                    ),

                    SizedBox(width: 8),

                    Chip(
                      label: Text("Orthopedics"),
                    ),

                    SizedBox(width: 8),

                    Chip(
                      label: Text("Cardiology"),
                    ),

                    SizedBox(width: 8),

                    Chip(
                      label: Text("Neurology"),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding:
                    EdgeInsets.all(12),

                child: Text(
                  "All Doctors",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),

              ...doctors.map(

                (doctor) {

                  return Card(

                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),

                    child: ListTile(

                      leading: CircleAvatar(
                        radius: 30,

                        backgroundImage:
                            doctor.profilePhoto != null
                                ? NetworkImage(
                                    "${UserService.baseUrl}/${doctor.profilePhoto}",
                                  )
                                : null,

                        child:
                            doctor.profilePhoto == null
                                ? const Icon(
                                    Icons.person,
                                  )
                                : null,
                      ),

                      title: Text(
                        doctor.fullName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      subtitle: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [

                          Text(
                            doctor.specialization,
                          ),

                          Text(
                            doctor.department,
                          ),
                        ],
                      ),

                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                      ),

                      onTap: () {

                        Navigator.push(

                          context,

                          MaterialPageRoute(

                            builder: (_) => DoctorPublicProfilePage(
                                doctorId: doctor.id,
                                isOwnProfile: false,
                              ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}