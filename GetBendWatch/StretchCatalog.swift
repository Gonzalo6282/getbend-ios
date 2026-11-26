import Foundation

/// The 14 stretches (same as the iPhone's Home top row), with their icons.
/// Generated from InYoga/Menu Controller/Model/Collection.swift.
enum StretchCatalog {
    struct Item { let name: String; let icon: String }

    static let items: [Item] = [
        .init(name: "Cat cow", icon: "cat-cow-icon"),
        .init(name: "Child's pose", icon: "child-pose-icon"),
        .init(name: "Thread the needle", icon: "thread-needle-icon"),
        .init(name: "Cobra", icon: "cobra-pose-icon"),
        .init(name: "Alternate lats", icon: "alternate-lats-icon"),
        .init(name: "Hamstring stretch", icon: "hamstring-stretch-icon"),
        .init(name: "Walk the dog", icon: "walk-dog-icon"),
        .init(name: "Torso rotation", icon: "torso-rotation-icon"),
        .init(name: "Piriformis stretch", icon: "piriformis-stretch-icon"),
        .init(name: "Neck stretch", icon: "neck-stretch-icon"),
        .init(name: "Happy baby", icon: "baby-pose-icon"),
        .init(name: "Knee hug", icon: "knee-hug-icon"),
        .init(name: "Sleeping pigeon", icon: "sleeping-pigeon-icon"),
        .init(name: "Pigeon", icon: "pigeon-pose-icon"),
    ]
}
