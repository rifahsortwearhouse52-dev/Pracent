import Foundation
import SwiftUI

// MARK: - Safe food model

struct FoodItem: Identifiable {
    let id = UUID()
    let name: String
    let note: String
}

struct FoodCategory: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let emoji: String
    let tint: Color
    let items: [FoodItem]
}

struct AvoidItem: Identifiable {
    let id = UUID()
    let emoji: String
    let name: String
    let reason: String
}

// MARK: - Content (general guidance for pancreatitis + liver cirrhosis:
// low fat, low salt, no alcohol, small frequent meals)

enum FoodData {
    static let safeCategories: [FoodCategory] = [
        FoodCategory(
            title: "Fruits",
            subtitle: "Ripe & gentle on digestion",
            emoji: "🍌",
            tint: .peachSoft,
            items: [
                FoodItem(name: "Banana (ripe)", note: "1–2 per day, easy energy"),
                FoodItem(name: "Papaya", note: "Soft, easy to digest"),
                FoodItem(name: "Stewed apple", note: "Cooked, without peel"),
                FoodItem(name: "Pear", note: "Ripe and soft"),
                FoodItem(name: "Watermelon", note: "Hydrating, small portions"),
                FoodItem(name: "Blueberries / pomegranate", note: "Antioxidant rich"),
            ]
        ),
        FoodCategory(
            title: "Vegetables",
            subtitle: "Steamed or boiled, very little oil",
            emoji: "🥕",
            tint: .leafPale,
            items: [
                FoodItem(name: "Boiled potato", note: "No frying"),
                FoodItem(name: "Carrot & pumpkin", note: "Steamed or boiled"),
                FoodItem(name: "Spinach (cooked)", note: "Well cooked, light"),
                FoodItem(name: "Bottle gourd (lau)", note: "Very liver friendly"),
                FoodItem(name: "Zucchini / green beans", note: "Soft cooked"),
                FoodItem(name: "Cucumber (peeled)", note: "Raw, small amounts"),
            ]
        ),
        FoodCategory(
            title: "Grains",
            subtitle: "Main energy source",
            emoji: "🍚",
            tint: .mintSoft,
            items: [
                FoodItem(name: "Oatmeal", note: "Best breakfast, water or low-fat milk"),
                FoodItem(name: "White rice", note: "Plain, with light curry"),
                FoodItem(name: "Vegetable khichuri", note: "Thin, low oil & low salt"),
                FoodItem(name: "Whole-wheat toast", note: "Without butter"),
                FoodItem(name: "Rice porridge", note: "Good on weak days"),
            ]
        ),
        FoodCategory(
            title: "Protein",
            subtitle: "Lean only — boiled or steamed",
            emoji: "🐟",
            tint: Color(hex: 0xDFEFFA),
            items: [
                FoodItem(name: "Skinless chicken breast", note: "Boiled or steamed"),
                FoodItem(name: "White fish", note: "Tilapia / cod — steamed, not fried"),
                FoodItem(name: "Egg whites", note: "Avoid yolk in pancreatitis flare-ups"),
                FoodItem(name: "Thin dal", note: "Watery, light tempering"),
                FoodItem(name: "Tofu", note: "Plant protein, low fat"),
                FoodItem(name: "Low-fat yogurt", note: "Small portion, plain"),
            ]
        ),
        FoodCategory(
            title: "Drinks",
            subtitle: "Unless your doctor limited fluids",
            emoji: "🥥",
            tint: Color(hex: 0xE8F3FB),
            items: [
                FoodItem(name: "Plain water", note: "Sip through the day"),
                FoodItem(name: "Coconut water", note: "Natural electrolytes"),
                FoodItem(name: "Barley water", note: "Classic liver-friendly drink"),
                FoodItem(name: "Chamomile tea", note: "Caffeine free"),
                FoodItem(name: "Diluted fresh juice", note: "No added sugar"),
            ]
        ),
        FoodCategory(
            title: "Eating tips",
            subtitle: "How to eat matters as much as what",
            emoji: "💡",
            tint: Color(hex: 0xF1EAFB),
            items: [
                FoodItem(name: "5–6 small meals", note: "Small frequent meals reduce pancreas load"),
                FoodItem(name: "Boil, steam or bake", note: "Never deep fry"),
                FoodItem(name: "Salt below 5 g/day", note: "Even less if fluid build-up (ascites)"),
                FoodItem(name: "Light early dinner", note: "Finish 2–3 hours before sleep"),
                FoodItem(name: "Weigh weekly", note: "Muscle loss is common — track it"),
            ]
        ),
    ]

    static let avoidItems: [AvoidItem] = [
        AvoidItem(emoji: "🚫", name: "Alcohol — any amount", reason: "The single most harmful thing for both liver and pancreas"),
        AvoidItem(emoji: "🍟", name: "Fried & oily food", reason: "High fat triggers pancreatic pain"),
        AvoidItem(emoji: "🥩", name: "Red meat & organ meat", reason: "Too much fat and protein load"),
        AvoidItem(emoji: "🌭", name: "Sausages, salami, bacon", reason: "Processed, fatty, very salty"),
        AvoidItem(emoji: "🧈", name: "Butter, ghee, cheese, cream", reason: "Saturated fat — replace with tiny oil"),
        AvoidItem(emoji: "🥛", name: "Full-fat milk", reason: "Choose low-fat or skim only"),
        AvoidItem(emoji: "🌶", name: "Spicy food, pickles, chutney", reason: "Irritates digestion"),
        AvoidItem(emoji: "🥡", name: "Chips, instant noodles, packaged snacks", reason: "High salt, fat and preservatives"),
        AvoidItem(emoji: "🦪", name: "Raw shellfish", reason: "Infection risk with cirrhosis (Vibrio)"),
        AvoidItem(emoji: "🧂", name: "Extra salt, papad, soy sauce", reason: "Salt causes fluid build-up in cirrhosis"),
        AvoidItem(emoji: "🥤", name: "Sugary drinks, cakes, pastries", reason: "Blood sugar swings, fatty liver"),
        AvoidItem(emoji: "🍊", name: "Grapefruit", reason: "Can interfere with some liver medicines"),
    ]

    static let dailyTips: [String] = [
        "Never drink alcohol — even a small amount.",
        "Eat small meals, 5–6 times a day instead of 3 big ones.",
        "If fluid builds up in the belly (ascites), strictly limit salt.",
        "Keep dinner light and finish it 2–3 hours before bedtime.",
        "Take every medicine exactly at its time — set reminders here.",
        "Report yellow eyes, swelling, confusion or black stool to your doctor immediately.",
        "Ask your doctor before taking any painkiller, herbal or new supplement.",
    ]
}
