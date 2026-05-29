//
//  AddObjectView.swift
//  SwiftChallenge
//
//  Created by Charles de Pluvié on 14/04/2023.
//

import SwiftUI

struct AddObjectView: View {
    
    @Binding var showAddObject : Bool
    
    var body: some View {
        VStack {
            HStack {
                Text("Add object")
                    .font(.title.bold())
                    .foregroundColor(.white)
                Spacer()
                Button {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        showAddObject = false
                    }
                } label: {
                    Text("Cancel")
                        .font(.callout)
                        .foregroundColor(.white)
                }

                    
                
            }.hAlign(.leading)
            ScrollView(.horizontal, showsIndicators: false) {
                
                HStack(spacing: 30) {
                    
                    Button {
                        ARManager.shared.actionStream.send(.placeObject(objectName: "plane"))
                        showAddObject = false
                    } label: {
                        Rectangle()
                            .frame(width: 100, height: 100)
                            .cornerRadius(20)
                            .foregroundColor(.black.opacity(0.03))
                            .overlay {
                                Image(systemName: "airplane")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 50, height: 50)
                                    .shadow(radius: 5)
                            }
                    }
                    
                    Button {
                        ARManager.shared.actionStream.send(.placeObject(objectName: "car"))
                        showAddObject = false
                    } label: {
                        Rectangle()
                            .frame(width: 100, height: 100)
                            .cornerRadius(20)
                            .foregroundColor(.black.opacity(0.03))
                            .overlay {
                                Image(systemName: "car")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 50, height: 50)
                                    .shadow(radius: 5)
                            }
                    }
                    
                    Button {
                        ARManager.shared.actionStream.send(.placeObject(objectName: "block"))
                        showAddObject = false
                    } label: {
                        Rectangle()
                            .frame(width: 100, height: 100)
                            .cornerRadius(20)
                            .foregroundColor(.black.opacity(0.03))
                            .overlay {
                                Image(systemName: "square.fill")
                                    .resizable()
                                    .frame(width: 50, height: 50)
                                    .shadow(radius: 5)
                            }
                    }
                    
                    Button {
                        ARManager.shared.actionStream.send(.placeObject(objectName: "sphere"))
                        showAddObject = false
                    } label: {
                        Rectangle()
                            .frame(width: 100, height: 100)
                            .cornerRadius(20)
                            .foregroundColor(.black.opacity(0.03))
                            .overlay {
                                Image(systemName: "circle.fill")
                                    .resizable()
                                    .frame(width: 50, height: 50)
                                    .shadow(radius: 5)
                            }
                    }
                    
                }
                .foregroundColor(.white.opacity(0.9))
            }
        }
        .padding()
        .background(Color.secondMenuBg)
        
    }
}

struct AddObjectView_Previews: PreviewProvider {
    static var previews: some View {
        AddObjectView(showAddObject: .constant(true))
    }
}
