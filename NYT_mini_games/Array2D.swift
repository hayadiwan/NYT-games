//
//  Array2D.swift
//  Liv Bday Gift
//
//  Created by Haya Diwan on 12/11/26.
//


import Foundation

struct Array2D<T> {
    let columns: Int
    let rows: Int
    private var storage: [T]

    init(columns: Int, rows: Int, defaultValue: T) {
        precondition(columns > 0 && rows > 0, "Array2D dimensions must be positive.")
        self.columns = columns
        self.rows = rows
        self.storage = Array(repeating: defaultValue, count: columns * rows)
    }

    subscript(column: Int, row: Int) -> T {
        get {
            precondition(isValid(column: column, row: row), "Index (\(column), \(row)) out of bounds.")
            return storage[row * columns + column]
        }
        set {
            precondition(isValid(column: column, row: row), "Index (\(column), \(row)) out of bounds.")
            storage[row * columns + column] = newValue
        }
    }

    func isValid(column: Int, row: Int) -> Bool {
        column >= 0 && column < columns && row >= 0 && row < rows
    }
}