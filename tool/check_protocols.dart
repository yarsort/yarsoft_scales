// Run without a Flutter engine, network socket or connected scale.
import '../test/cas_test.dart' as cas;
import '../test/promprylad_test.dart' as vis;
import '../test/technowagy_test.dart' as twp;
import '../test/session_test.dart' as session;

import '../test/price_test.dart' as price;

void main() {
  price.main();
  cas.main();
  vis.main();
  twp.main();
  session.main();
}
