import SwiftUI
import SwiftData

struct DietView: View {
    @Query(
        filter: #Predicate<RoutineActivity> { $0.categoryRaw == "meal" || $0.categoryRaw == "snack" },
        sort: [SortDescriptor(\RoutineActivity.hour), SortDescriptor(\RoutineActivity.minute)]
    )
    private var meals: [RoutineActivity]

    @State private var segment = 0

    init() {
        _meals = Query(
            filter: #Predicate<RoutineActivity> { $0.categoryRaw == "meal" || $0.categoryRaw == "snack" },
            sort: [SortDescriptor(\RoutineActivity.hour), SortDescriptor(\RoutineActivity.minute)]
        )
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Section", selection: $segment) {
                    Text("Meal plan").tag(0)
                    Text("Safe foods").tag(1)
                    Text("Avoid").tag(2)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 20)
                .padding(.bottom, 14)

                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        switch segment {
                        case 0: mealPlan
                        case 1: safeFoods
                        default: avoidList
                        }
                        DisclaimerFooter()
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 24)
                }
            }
            .background(AppBackground())
            .navigationTitle("Diet Guide")
        }
    }

    // MARK: - Meal plan

    private var mealPlan: some View {
        VStack(alignment: .leading, spacing: 10) {
            if meals.isEmpty {
                EmptyStateCard(
                    emoji: "🍽",
                    title: "No meals scheduled",
                    message: "Add meals and snacks in the Schedule tab — they will appear here as your daily meal plan."
                )
            } else {
                SectionHeader(title: "Today's meals")
                ForEach(meals) { meal in
                    HStack(spacing: 12) {
                        EmojiTile(emoji: meal.category.emoji, tint: meal.category.tint, size: 46)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(meal.title)
                                .font(.subheadline.bold())
                                .foregroundStyle(Color.ink)
                            if !meal.detail.isEmpty {
                                Text(meal.detail)
                                    .font(.caption)
                                    .foregroundStyle(Color.subtle)
                            }
                        }
                        Spacer()
                        Text(AppTime.text(hour: meal.hour, minute: meal.minute))
                            .font(.footnote.bold())
                            .foregroundStyle(Color.leafDark)
                    }
                    .card()
                }
            }

            HStack(alignment: .top, spacing: 12) {
                EmojiTile(emoji: "🌿", tint: .leafPale)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Golden rule")
                        .font(.subheadline.bold())
                        .foregroundStyle(Color.ink)
                    Text("Low fat, low salt, no alcohol, small frequent meals. Boil or steam instead of frying.")
                        .font(.footnote)
                        .foregroundStyle(Color.subtle)
                }
                Spacer(minLength: 0)
            }
            .card(tint: .leafPale.opacity(0.6))
        }
    }

    // MARK: - Safe foods

    private var safeFoods: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(FoodData.safeCategories) { category in
                NavigationLink {
                    FoodCategoryDetailView(category: category)
                } label: {
                    HStack(spacing: 12) {
                        EmojiTile(emoji: category.emoji, tint: category.tint, size: 50)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(category.title)
                                .font(.subheadline.bold())
                                .foregroundStyle(Color.ink)
                            Text(category.subtitle)
                                .font(.caption)
                                .foregroundStyle(Color.subtle)
                        }
                        Spacer()
                        Text("\(category.items.count) items")
                            .font(.caption2)
                            .foregroundStyle(Color.subtle)
                        Image(systemName: "chevron.right")
                            .font(.caption.bold())
                            .foregroundStyle(Color.subtle)
                    }
                    .card()
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Avoid

    private var avoidList: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                EmojiTile(emoji: "🚫", tint: .roseSoft)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Strictly avoid")
                        .font(.subheadline.bold())
                        .foregroundStyle(Color.ink)
                    Text("These can trigger pancreatic pain or worsen liver damage.")
                        .font(.footnote)
                        .foregroundStyle(Color.subtle)
                }
                Spacer(minLength: 0)
            }
            .card(tint: Color(hex: 0xFFF3F1))

            ForEach(FoodData.avoidItems) { item in
                HStack(spacing: 12) {
                    Text(item.emoji)
                        .font(.title3)
                        .frame(width: 34)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.name)
                            .font(.subheadline.bold())
                            .foregroundStyle(Color.ink)
                        Text(item.reason)
                            .font(.caption)
                            .foregroundStyle(Color.subtle)
                    }
                    Spacer()
                }
                .card()
            }
        }
    }
}

struct FoodCategoryDetailView: View {
    let category: FoodCategory

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                ForEach(category.items) { item in
                    HStack(spacing: 12) {
                        Circle()
                            .fill(Color.leaf)
                            .frame(width: 8, height: 8)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.name)
                                .font(.subheadline.bold())
                                .foregroundStyle(Color.ink)
                            Text(item.note)
                                .font(.caption)
                                .foregroundStyle(Color.subtle)
                        }
                        Spacer()
                    }
                    .card()
                }
                DisclaimerFooter()
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(AppBackground())
        .navigationTitle(category.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
