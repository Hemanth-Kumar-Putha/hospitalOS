import 'package:flutter/material.dart';

import '../models/doctor.dart';
import '../services/user_service.dart';
import '../pages/doctor_public_profile_page.dart';

class FeaturedDoctorsCarousel
    extends StatelessWidget {

  const FeaturedDoctorsCarousel({
    super.key,
  });

  @override
  Widget build(BuildContext context) {

    return FutureBuilder<List<Doctor>>(

      future:
          UserService.getFeaturedDoctors(),

      builder: (context, snapshot) {

        if (!snapshot.hasData) {
          return const SizedBox(
            height: 300,
          );
        }

        final doctors =
            snapshot.data!;

        return SizedBox(

          height: 320,

          child: PageView.builder(

            itemCount:
                doctors.length,

            itemBuilder:
                (context, index) {

              final doctor =
                  doctors[index];

              return GestureDetector(

                onTap: () {

                  Navigator.push(

                    context,

                    MaterialPageRoute(

                      builder: (_) =>
                          DoctorPublicProfilePage(
                        doctorId:
                            doctor.id,
                        isOwnProfile:
                            false,
                      ),
                    ),
                  );
                },

                child: Card(

                  margin:
                      const EdgeInsets.all(20),

                  child: Column(

                    mainAxisAlignment:
                        MainAxisAlignment.center,

                    children: [

                      CircleAvatar(

                        radius: 60,

                        backgroundImage:
                            doctor.profilePhoto != null
                                ? NetworkImage(
                                    "${UserService.baseUrl}/${doctor.profilePhoto}",
                                  )
                                : null,
                      ),

                      const SizedBox(
                        height: 20,
                      ),

                      Text(
                        doctor.fullName,
                        style:
                            const TextStyle(
                          fontSize: 24,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      Text(
                        doctor.designation,
                      ),

                      Text(
                        doctor.department,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}