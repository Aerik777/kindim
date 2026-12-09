import 'package:flutter_test/flutter_test.dart';
import 'package:kindim/core/nutrition/traffic_lights.dart';

void main() {
  test('UK FSA thresholds per 100 g, including the exact boundaries', () {
    const s = LimitedNutrient.sugars;
    expect(trafficLight(s, 5), TrafficLight.low);
    expect(trafficLight(s, 5.1), TrafficLight.medium);
    expect(trafficLight(s, 22.5), TrafficLight.medium);
    expect(trafficLight(s, 22.6), TrafficLight.high);

    expect(trafficLight(LimitedNutrient.fat, 3), TrafficLight.low);
    expect(trafficLight(LimitedNutrient.fat, 17.6), TrafficLight.high);
    expect(trafficLight(LimitedNutrient.satFat, 1.5), TrafficLight.low);
    expect(trafficLight(LimitedNutrient.satFat, 5), TrafficLight.medium);
    expect(trafficLight(LimitedNutrient.salt, 0.3), TrafficLight.low);
    expect(trafficLight(LimitedNutrient.salt, 1.6), TrafficLight.high);
  });

  test('unknown amount has no light', () {
    expect(trafficLight(LimitedNutrient.salt, null), isNull);
  });
}
