/// Domain enumerations for disaster relief supply coordination.
enum SupplyCategory {
  water('Drinking Water'),
  food('Food & Rations'),
  medical('First Aid'),
  power('Power & Flashlights'),
  hygiene('Hygiene Products'),
  shelter('Essential Supplies');

  const SupplyCategory(this.label);
  final String label;

  static SupplyCategory fromName(String name) => SupplyCategory.values.firstWhere(
        (e) => e.name == name,
        orElse: () => SupplyCategory.water,
      );
}

enum UrgencyLevel {
  critical('Critical'),
  high('High'),
  medium('Medium'),
  low('Low');

  const UrgencyLevel(this.label);
  final String label;

  static UrgencyLevel fromName(String name) => UrgencyLevel.values.firstWhere(
        (e) => e.name == name,
        orElse: () => UrgencyLevel.medium,
      );
}

enum RequestStatus {
  pending('Pending'),
  dispatched('Dispatched'),
  delivered('Delivered');

  const RequestStatus(this.label);
  final String label;

  RequestStatus get next => switch (this) {
        RequestStatus.pending => RequestStatus.dispatched,
        RequestStatus.dispatched => RequestStatus.delivered,
        RequestStatus.delivered => RequestStatus.delivered,
      };

  static RequestStatus fromName(String name) => RequestStatus.values.firstWhere(
        (e) => e.name == name,
        orElse: () => RequestStatus.pending,
      );
}

enum HubStatus {
  operational('Operational'),
  strained('High Load'),
  offline('Offline');

  const HubStatus(this.label);
  final String label;

  static HubStatus fromName(String name) => HubStatus.values.firstWhere(
        (e) => e.name == name,
        orElse: () => HubStatus.operational,
      );
}

enum ListingAvailability {
  available('Available'),
  limited('Limited'),
  claimed('Claimed');

  const ListingAvailability(this.label);
  final String label;

  ListingAvailability get next => switch (this) {
        ListingAvailability.available => ListingAvailability.limited,
        ListingAvailability.limited => ListingAvailability.claimed,
        ListingAvailability.claimed => ListingAvailability.available,
      };

  static ListingAvailability fromName(String name) =>
      ListingAvailability.values.firstWhere(
        (e) => e.name == name,
        orElse: () => ListingAvailability.available,
      );
}
