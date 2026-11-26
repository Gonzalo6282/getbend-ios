

import Foundation

struct Collection {
    
    let programName: String
    let shortDescription: String
    let description: String
    let imageName: String
    let descriptionImage: String
    let videoUrl: String
    
    static func fetchCollection() -> [Collection] {
        
        let v1 = Collection(programName: "Cat cow", shortDescription: "Cat cow stretch position", description: "To perform the Cat-Cow stretch, start in a tabletop position with hands under shoulders and knees under hips, inhale to drop your belly, lift your chest, and gaze upward for Cow Pose, then exhale to round your back, tuck your chin, and draw your belly button toward your spine for Cat Pose, repeating smoothly with your breath.", imageName: "cow-image", descriptionImage: "exercise-one-image", videoUrl: "cow-exercise")

        let v2 = Collection(programName: "Child pose", shortDescription: "Child pose stretch position", description: "To perform the Child's Pose stretch, start in a kneeling position, sit back on your heels, lower your chest toward the floor, extend your arms forward with palms down, and rest your forehead on the ground while breathing deeply.", imageName: "child-image", descriptionImage: "exercise-two-image", videoUrl: "child-exercise")

        let v3 = Collection(programName: "Thread needle", shortDescription: "Thread needle stretch position", description: "To perform the Thread the Needle stretch, start in a tabletop position with hands under shoulders and knees under hips, inhale and lift your right arm toward the ceiling, then exhale to thread your right arm under your left arm, lowering your right shoulder and cheek to the floor while keeping your left hand pressing into the ground, and hold while breathing deeply.", imageName: "thread-image", descriptionImage: "exercise-three-image", videoUrl: "thread-exercise")

        let v4 = Collection(programName: "Cobra", shortDescription: "Cobra stretch position", description: "To perform the Cobra stretch, lie face down with your legs extended and tops of your feet pressing into the floor, place your hands under your shoulders, inhale as you press into your palms to lift your chest and head, extending your elbows slightly and keeping your elbows close to your body, and gently arch your back while looking forward or slightly upward, holding the stretch and breathing deeply.", imageName: "cobra-image", descriptionImage: "exercise-four-image", videoUrl: "cobra-exercise")

        let v5 = Collection(programName: "Alternate lats", shortDescription: "Alternate lats stretch position", description: "To perform the Alternate Lats stretch while sitting, start by sitting with your legs crossed or extended in front of you, reach your right arm overhead, and lean your torso to the left, keeping your left hand on the floor for support, stretching your right side, then hold the position and breathe deeply before switching sides.", imageName: "lats-image", descriptionImage: "exercise-five-image", videoUrl: "lats-exercise")

        let v6 = Collection(programName: "Hamstring stretch", shortDescription: "Hamstring stretch position", description: "To perform the hamstring stretch with one leg extended in the air, lie on your back with one leg flat on the floor and the other leg extended upward, holding the back of your raised leg with both hands, keeping your knee straight and foot flexed, gently pulling the leg toward your torso to deepen the stretch, and holding the position while breathing deeply before switching sides.", imageName: "hamstring-image", descriptionImage: "exercise-six-image", videoUrl: "hamstring-exercise")

        let v7 = Collection(programName: "Walk the dog", shortDescription: "Walk the dog stretch position", description: "To perform the Walk the Dog stretch, start in a downward dog position with your hands and feet on the floor, hips lifted, and your body forming an inverted V. Slowly alternate bending each knee, lowering one heel toward the floor while keeping the other leg straight, as if you're walking your feet one at a time, gently stretching your calves and hamstrings, and continue moving slowly while breathing deeply.", imageName: "dog-image", descriptionImage: "exercise-seven-image", videoUrl: "dog-exercise")

        let v8 = Collection(programName: "Piriformis stretch", shortDescription: "Piriformis stretch position", description: "To perform the piriformis stretch while lying on the floor, lie on your back with both knees bent and feet flat on the floor, cross your right ankle over your left knee, then gently pull your left thigh toward your chest with both hands, keeping your right knee gently pressing away from your body, and hold the stretch while breathing deeply before switching sides.", imageName: "piriformis-image", descriptionImage: "exercise-eight-image", videoUrl: "piriformis-exercise")

        let v9 = Collection(programName: "Neck stretch", shortDescription: "Neck stretch position", description: "To perform the neck stretch while sitting cross-legged, sit up tall with your spine straight, gently drop your right ear toward your right shoulder, and use your right hand to gently press down on your left temple to deepen the stretch, keeping your left shoulder relaxed, hold the position and breathe deeply before switching sides.", imageName: "neck-image", descriptionImage: "exercise-nine-image", videoUrl: "neck-exercise")

        let v10 = Collection(programName: "Happy baby", shortDescription: "Happy baby pose stretch position", description: "To perform the Happy Baby Pose stretch, lie on your back with your knees bent toward your chest, grab the outsides of your feet with your hands, and gently pull your knees toward the floor, keeping them wide apart and your feet flexed, while relaxing your head and neck on the floor, holding the position and breathing deeply.", imageName: "happy-image", descriptionImage: "exercise-ten-image", videoUrl: "happy-exercise")

        let v11 = Collection(programName: "Knee hug", shortDescription: "Knee hug stretch position", description: "To perform the Knee Hug stretch with one leg extended, lie on your back with one leg extended on the floor and the other knee bent toward your chest, wrap your arms around the bent knee, gently pulling it toward your body while keeping your head and neck relaxed on the floor, hold the stretch and breathe deeply, then switch sides.", imageName: "knee-hug-image", descriptionImage: "exercise-eleven-image", videoUrl: "knee-hug-exercise")

        let v12 = Collection(programName: "Sleeping pigeon", shortDescription: "Sleeping pigeon stretch position", description: "To perform the Pigeon stretch, start in a tabletop position, bring your right knee forward and place it behind your right wrist while extending your left leg straight back, keeping your hips square and lowered toward the floor. Keep your torso upright or gently lean forward to deepen the stretch, and hold the position while breathing deeply before switching sides.", imageName: "pigeon-image", descriptionImage: "exercise-twelve-image", videoUrl: "pigeon-exercise")

        let v13 = Collection(programName: "Torso rotation", shortDescription: "Torso rotation stretch position", description: "To perform the torso rotation stretch while sitting in a crossed-leg or lotus position, sit up tall with your spine straight, place your right hand on your left knee and your left hand behind you on the floor for support, inhale to lengthen your spine, and as you exhale, gently rotate your torso to the left, looking over your left shoulder, holding the position and breathing deeply before switching sides.", imageName: "torso-image", descriptionImage: "exercise-thirteen-image", videoUrl: "torso-exercise")


        return [v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13]
    }
}
