//
//  CodeBreaker.swift
//  Codebreaker
//
//  Created by Kota Ravindra Reddy on 31/08/26.
//

import SwiftUI

typealias Peg  = Color

struct CodeBreaker {
    var masterCode : Code = Code(kind: .master)
    var guess : Code = Code(kind: .guess)
    var attempts : [Code] = []
    
    let pegChoices : [Peg]
    
    init(pegChoices:[Peg]=[.red,.yellow,.green,.blue,.orange]){
        self.pegChoices=pegChoices
        masterCode.randomize(from: pegChoices)
    }
    
    mutating func Reset(){
        // Reset current guess to all missing/clear pegs and clear attempts
        guess.pegs = Array(repeating: .clear, count: 4)
        guess.kind = .guess
        attempts = []
    }
    
    mutating func changeGuessPeg(at index: Int){
        let existing = guess.pegs[index]
        if let indexOfExistingPegIndex = pegChoices.firstIndex(of: existing){
            let newPegIndex = (indexOfExistingPegIndex + 1) % pegChoices.count
            guess.pegs[index] = pegChoices[newPegIndex]
        }else{
            guess.pegs[index]  = pegChoices.first ?? Code.missingpegs
        }
    }
    
    mutating func attemptGuess(){
        var attempt = guess
        let counts = guess.pegs.filter { $0 == Code.missingpegs }.count
        if counts == 0 {
            attempt.kind = .attempt(guess.matchagainst(against: masterCode))        //  if we dont change this , the old guess on click will change the new colors thats a bug we noticed
            attempts.append(attempt)
        }
    }
    
}


struct Code {
    var pegs : [Peg] = Array(repeating: .clear, count: 4)
    var kind : Kind
    static let missingpegs : Peg = .clear
    
    
    enum Kind :Equatable {
        case master
        case guess
        case attempt([Match])
        case unknown
    }
    
    var matches:[Match]? {
        switch kind {
        case .attempt(let matches) : return matches
        default: return nil  // if it is not an attempt
        }
    }
    mutating func randomize  (from pegChoices:[Peg]){
        for index in pegs.indices{
            pegs[index]=pegChoices.randomElement() ?? Code.missingpegs
        }
        
    }
    func matchagainst(against otherCode: Code) -> [Match] {
        var pegsToMatch = otherCode.pegs
        
        let backwardsexactMatches = pegs.indices.reversed().map{ index in
            if pegsToMatch.count > index, pegsToMatch[index]==pegs[index]{
                pegsToMatch.remove(at: index)
                return Match.exact
            }else{
                return Match.nomatch
            }
        }
        let exactMatches = Array(backwardsexactMatches.reversed())

        return pegs.indices.map{ index in
            if exactMatches[index] != .exact , let matchIndex = pegsToMatch.firstIndex(where: pegs[index]){
                pegsToMatch.remove(at: matchIndex)
                return .inexact
            }else{
                return exactMatches[index]
            }
            
        }
    }

    
    
    
}
