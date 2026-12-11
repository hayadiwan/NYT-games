//
//  ArrayShuffle.swift
//  Liv Bday Gift
//
//  Created by Haya Diwan on 12/11/26.
//

import Foundation

extension Array {
    /// Returns a new array shuffled with the Fisher-Yates algorithm.
    func fisherYatesShuffled() -> [Element] {
        var copy = self
        copy.fisherYatesShuffle()
        return copy
    }

    /// Shuffles the array in place using the Fisher-Yates algorithm.
    mutating func fisherYatesShuffle() {
        guard count > 1 else { return }
        for index in stride(from: count - 1, through: 1, by: -1) {
            let randomIndex = Int.random(in: 0...index)
            if index != randomIndex {
                swapAt(index, randomIndex)
            }
        }
    }
}
