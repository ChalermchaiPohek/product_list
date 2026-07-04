import 'package:product_list/flavor_channel.dart';
import 'package:product_list/utils/base_bloc.dart';

class SplashScreenBloc extends BaseBloc {

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  Future<String?> getBuildFlavor() async {
    final flavor = await FlavorChannel.getFlavor();
    return flavor;
  }
}