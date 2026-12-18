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
    
    mutating func changeGuessPeg(at index: Int){
        let existing = guess.pegs[index]
        if let indexOfExistingPegIndex = pegChoices.firstIndex(of: existing){
            let newPegIndex = (indexOfExistingPegIndex + 1) % pegChoices.count
            guess.pegs[index] = pegChoices[newPegIndex]
        }else{
            guess.pegs[index]  = pegChoices.first ?? Code.missing
        }
    }
    
    mutating func attemptGuess(){
        var attempt = guess
        attempt.kind = .attempt(guess.matchagainst(against: masterCode))        //  if we dont change this , the old guess on click will change the new colors thats a bug we noticed
        attempts.append(attempt)
    }
    
}


struct Code {
    var pegs : [Peg] = Array(repeating: .clear, count: 4)
    var kind : Kind
    static let missing : Peg = .clear
    
    
    enum Kind :Equatable {
        case master
        case guess
        case attempt([Match])
        case unknown
    }
    
    var matches:[Match]{
        switch kind {
        case .attempt(let matches) : return matches
        default: return []
        }
    }
    mutating func randomize  (from pegChoices:[Peg]){
        for index in pegChoices.indices{
            pegs[index]=pegChoices.randomElement() ?? Code.missing
        }
        
    }
    func matchagainst(against otherCode: Code) -> [Match] {
        var results:[Match] = Array(repeating: .nomatch, count: pegs.count)
        var pegsToMatch = otherCode.pegs
        for index in pegs.indices.reversed(){
            if pegsToMatch.count > index, pegsToMatch[index]==pegs[index]{
                results[index] = .exact
                pegsToMatch.remove(at: index)
            }
        }
        
        for index in pegs.indices{
            if results[index] != .exact{
                if let matchIndex = pegsToMatch.firstIndex(of: pegs[index]){
                    results[index] = .inexact
                    pegsToMatch.remove(at: matchIndex)
                }
            }
        }
        return results
    }

    
    
    
}
