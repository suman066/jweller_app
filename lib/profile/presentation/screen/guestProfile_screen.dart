import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rb_jewellers/authentication/presentation/widget/phone_number_form.dart';
import 'package:rb_jewellers/profile/domain/profile.dart';

import '../../../app/domain/core/constants.dart';
import '../../../app/presentation/widgets/dotted_red_bg.dart';
import '../../../authentication/application/auth_bloc/sign_in_bloc/sign_in_bloc.dart';


class GuestProfileViewScreen extends StatefulWidget {
  const GuestProfileViewScreen({super.key});

  @override
  State<GuestProfileViewScreen> createState() => _GuestProfileViewScreenState();
}

class _GuestProfileViewScreenState extends State<GuestProfileViewScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SignInBloc(),
      child: DottedRedBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                SizedBox(height: 150,),
                  thickSpace,
                  thickSpace,
                  thickSpace,
                  const PhoneNumberForm(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
