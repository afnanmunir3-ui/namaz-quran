import SwiftUI

struct QiblaView: View {
    @EnvironmentObject var settings: AppSettings
    @EnvironmentObject var location: LocationManager

    var lat: Double { location.location?.coordinate.latitude ?? settings.latitude }
    var lng: Double { location.location?.coordinate.longitude ?? settings.longitude }
    var bearing: Double { QiblaMath.bearing(fromLat: lat, lng: lng) }
    var distance: Double { QiblaMath.distanceKm(fromLat: lat, lng: lng) }
    var needleRotation: Double {
        if location.heading >= 0 { return bearing - location.heading }
        return bearing
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                Text("Qibla ki simt: \(Int(bearing.rounded()))° — \(QiblaMath.directionName(bearing))")
                    .font(.headline)
                Text("Kaaba se faasla: \(Int(distance.rounded())) km")
                    .foregroundColor(.gray)
                if location.location != nil {
                    Text("GPS location use ho rahi hai").font(.caption).foregroundColor(.green)
                } else {
                    Text("GPS nahi mila — \(settings.city) ke coordinates use ho rahe hain").font(.caption).foregroundColor(.orange)
                }

                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.4), lineWidth: 2)
                        .frame(width: 260, height: 260)
                    ForEach(0..<12, id: \.self) { i in
                        Rectangle()
                            .fill(Color.gray.opacity(0.5))
                            .frame(width: 2, height: i % 3 == 0 ? 16 : 8)
                            .offset(y: -122)
                            .rotationEffect(.degrees(Double(i) * 30))
                    }
                    Text("N").font(.headline).offset(y: -100)
                    Text("S").font(.headline).offset(y: 100)
                    Text("E").font(.headline).offset(x: 100)
                    Text("W").font(.headline).offset(x: -100)
                    VStack(spacing: 0) {
                        Image(systemName: "location.north.fill")
                            .font(.system(size: 44))
                            .foregroundColor(.green)
                        Text("Kaaba")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.green)
                        Spacer()
                    }
                    .frame(height: 230)
                    .rotationEffect(.degrees(needleRotation))
                    Circle().fill(Color.green).frame(width: 10, height: 10)
                }
                .frame(width: 280, height: 280)

                if location.heading >= 0 {
                    Text("Phone ko seedha rakho aur hara teer Kaaba ki taraf ghumao. Jab teer upar ki taraf ho, wahi Qibla hai.")
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                } else {
                    Text("Compass nahi mila. Teer Shumaal (North) se \(Int(bearing.rounded()))° par hai — phone ka compass khol kar usi simt munh karo.")
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                }

                Button("Location ki ijazat do / GPS on karo") {
                    location.start()
                }
                .buttonStyle(.borderedProminent)

                Text("Note: Phone ke qareeb lohay ki cheez ya magnet ho to compass ghalat ho sakta hai. Phone ko 8 ki shakal mein ghumane se compass theek hota hai.")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
            }
            .padding()
        }
        .navigationTitle("Qibla")
        .onAppear { location.start() }
        .onDisappear { location.stop() }
    }
}
