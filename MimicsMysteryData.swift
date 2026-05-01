import Foundation

struct MimicsCard {
    let word: String
    let forbidden: [String]
}

let mimicsCards: [MimicsCard] = [
    MimicsCard(
        word: "White Toes",
        forbidden: ["Pedicure", "Girlfriend", "Skilla Baby", "Nails", "For the ___"]
    ),
    MimicsCard(
        word: "Coney Dog",
        forbidden: ["Hot dog", "Chili", "American Coney", "Lafayette", "Mustard"]
    ),
    MimicsCard(
        word: "Belle Isle",
        forbidden: ["Island", "Detroit River", "Park", "Bridge", "Aquarium"]
    ),
    MimicsCard(
        word: "Woodward Ave",
        forbidden: ["Cruise", "Main street", "Dream Cruise", "Cars", "Avenue"]
    ),
    MimicsCard(
        word: "Techno",
        forbidden: ["Movement", "Music", "Electronic", "Detroit sound", "DJ"]
    ),
    MimicsCard(
        word: "313",
        forbidden: ["Area code", "Detroit", "Phone", "Number", "Michigan"]
    ),
    MimicsCard(
        word: "Motown",
        forbidden: ["Record label", "Motor City", "Berry Gordy", "Music", "Hitsville"]
    ),
    MimicsCard(
        word: "Campus Martius",
        forbidden: ["Park", "Downtown", "Ice rink", "Fountain", "Festival"]
    ),
    MimicsCard(
        word: "Big Sean",
        forbidden: ["Rapper", "Sean Anderson", "G.O.O.D. Music", "Detroit rapper", "Finally Famous"]
    ),
    MimicsCard(
        word: "Greektown",
        forbidden: ["Casino", "Food", "Greek", "Neighborhood", "Restaurant"]
    ),
    MimicsCard(
        word: "Eastern Market",
        forbidden: ["Farmers", "Market", "Produce", "Saturday", "Vendors"]
    ),
    MimicsCard(
        word: "Joe Louis Arena",
        forbidden: ["Hockey", "Red Wings", "Stadium", "Downtown", "Concert"]
    ),
    MimicsCard(
        word: "Dequindre Cut",
        forbidden: ["Greenway", "Trail", "Bike path", "Eastern Market", "Graffiti"]
    ),
    MimicsCard(
        word: "Fox Theatre",
        forbidden: ["Concert", "Show", "Downtown", "Historic", "Stage"]
    ),
    MimicsCard(
        word: "Packard Plant",
        forbidden: ["Abandoned", "Factory", "Cars", "Ruins", "Graffiti"]
    )
]
