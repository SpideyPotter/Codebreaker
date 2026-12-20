//
//  CodeBreakerView.swift
//  Codebreaker
//
//  Created by Kota Ravindra Reddy on 29/08/26.
//

import SwiftUI

struct CodeBreakerView: View {
    @State var game :CodeBreaker = CodeBreaker(pegChoices:[.green,.brown,.yellow,.red])
    var body: some View {
        VStack {
            view(for: game.masterCode)
            ScrollView {
                view(for: game.guess)
                ForEach(game.attempts.indices.reversed(), id: \.self){ index in
                    view(for: game.attempts[index])
                }
            }
            
       

        }
        .padding()
        Button("Reset"){
            game.Reset()
        }
        .font(.system(size: 40))
        .minimumScaleFactor(0.5)
    }
    var guessButton: some View{
        Button("Guess"){
            withAnimation {
                
                game.attemptGuess()
            }
        }
        .font(.system(size: 80))
        .minimumScaleFactor(0.1)
        
    }
    func view (for code :Code) -> some View {
        HStack{
            ForEach(code.pegs.indices,id: \.self){ index in
                RoundedRectangle(cornerRadius: 10)
                    .overlay{
                        if code.pegs[index] == Code.missingpegs{
                            RoundedRectangle(cornerRadius: 10).strokeBorder(Color.gray)
                        }
                    }
                    .contentShape(Rectangle())
                    .aspectRatio(1,contentMode: .fit )
                    .foregroundStyle(code.pegs[index])
                    .onTapGesture {
                        if(code.kind == .guess){
                            game.changeGuessPeg(at : index)
                        }
                    }
                
            }
            Rectangle().foregroundStyle(Color.clear).aspectRatio(1,contentMode: .fit).overlay{
                if let matches = code.matches{
                MatchMarkers(matches: matches)
            }else{
                if code.kind == .guess{
                    guessButton
                }
            }
            }
            // we need to get this work
            /*
             so the above matches need to get assigned to something
             naturally we are matching codes
             */
            
        }
    }
    
    
    
    
}

#Preview {
    CodeBreakerView()
}
