import Foundation

struct Question {
    let text: String
    let options: [String]
    let correctAnswer: String
}

let detroitQuestions: [Question] = [
    Question(
        text: "This narrative is set in a futuristic cyberpunk Detroit.",
        options: ["The Matrix", "RoboCop", "Beverly Hills Cop", "Detroit: Become Human"],
        correctAnswer: "Detroit: Become Human"
    ),
    Question(
        text: "What is the name of Detroit's iconic downtown park where festivals are held year-round?",
        options: ["Hart Plaza", "Belle Isle", "Campus Martius", "Palmer Park"],
        correctAnswer: "Campus Martius"
    ),
    Question(
        text: "Which Detroit-founded record label launched Stevie Wonder and Marvin Gaye?",
        options: ["Def Jam", "Motown", "Bad Boy", "Death Row"],
        correctAnswer: "Motown"
    ),
    Question(
        text: "Detroit's Movement festival celebrates which genre of music?",
        options: ["Jazz", "R&B", "Electronic / Techno", "Gospel"],
        correctAnswer: "Electronic / Techno"
    ),
    Question(
        text: "Which avenue is known as Detroit's Avenue of Fashion?",
        options: ["Woodward Ave", "Grand River Ave", "Livernois Ave", "Jefferson Ave"],
        correctAnswer: "Livernois Ave"
    ),
    Question(
        text: "What automotive company was founded in Detroit in 1903?",
        options: ["General Motors", "Chrysler", "Dodge", "Ford Motor Company"],
        correctAnswer: "Ford Motor Company"
    ),
    Question(
        text: "The Heidelberg Project is an outdoor art environment on which street?",
        options: ["Gratiot Ave", "Heidelberg Street", "Woodward Ave", "Seven Mile Rd"],
        correctAnswer: "Heidelberg Street"
    ),
    Question(
        text: "Which Detroit rapper released the debut album Finally Famous?",
        options: ["Danny Brown", "Royce da 5'9", "Big Sean", "Skilla Baby"],
        correctAnswer: "Big Sean"
    ),
    Question(
        text: "What is the name of the free outdoor art installation that covers several houses in Detroit?",
        options: ["The Dequindre Cut", "Heidelberg Project", "Eastern Market", "The Belt"],
        correctAnswer: "Heidelberg Project"
    ),
    Question(
        text: "Which Detroit neighborhood is home to the famous Coney Island hot dog restaurants?",
        options: ["Greektown", "Corktown", "Downtown", "New Center"],
        correctAnswer: "Downtown"
    )
]
  
