//
//  IDE.swift
//  SwiftChallenge
//
//  Created by Charles de Pluvié on 16/04/2023.
//

import SwiftUI
import Highlightr
import ARKit
import RealityKit


struct IDE: View {
    
    //MARK: View Properties
    @Binding var isShowingEditor : Bool
    @Binding var isShowingObjectInfo : Bool
    
    @State var isShowingCodeInfo : Bool = true
    @State var isShowingQuitAlert : Bool = false
    
    //MARK: Data propeeties
    @ObservedObject var arView : CustomARView
    @Binding var objectFound : Object?
    @State var objectEntity : Object
    
    //MARK: Functions
    func saveCode() {
        if let entityIndex = arView.entityList.firstIndex(where: {$0.id == objectEntity.id}) {
            arView.entityList[entityIndex].stringCode = objectEntity.stringCode
            isShowingEditor = false
            objectFound = arView.entityList[entityIndex]
            //arView.session.run(arView.ARConfiguration)
        }
    }
    
    func countNumberOfLine() -> Int {
        var rowCounter = 0
        objectEntity.stringCode.enumerateLines { line, stop in
            rowCounter += 1
        }
        return rowCounter
    }
    
    var body: some View {
        ZStack {
            Color.codeBg
                .ignoresSafeArea()
            VStack {
                // Header bar
                HStack {
                    Button {
                        if let entityIndex = arView.entityList.firstIndex(where: {$0.id == objectEntity.id}) {
                            if arView.entityList[entityIndex].stringCode != objectEntity.stringCode {
                                isShowingQuitAlert = true
                            } else {
                                isShowingEditor = false
                            }

                        }
                    } label: {
                        Label("Back to AR", systemImage: "chevron.backward")
                            .font(.callout.bold())
                            .foregroundColor(.white)
                    }
                    .alert(isPresented:$isShowingQuitAlert) {
                        Alert(title: Text("Quit without saving"), message: Text("Are you sure you want to close the editor without saving?"), primaryButton: Alert.Button.default(Text("Don't save"), action: {
                            isShowingEditor = false
                        }), secondaryButton: Alert.Button.cancel(Text("Cancel")))
                    }
                    
                    Spacer()
                    
                    Text(objectEntity.name)
                        .font(.title2.bold())
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Button {
                        do {
                            let newObject = try ScriptInterpreter(object: objectEntity).executeScript()
                            if let objectIndex = arView.entityList.firstIndex(where: {$0.id == newObject.id}) {
                                arView.entityList[objectIndex] = newObject
                                arView.entityList[objectIndex].stringCode = objectEntity.stringCode
                            }
                        } catch {
                            print("ERROR : \(error.localizedDescription)")
                        }
                        
                    } label: {
                        Image(systemName: "play.fill")
                            .font(.callout.bold())
                            .foregroundColor(.white)
                    }
                    .padding(.trailing, 50)
                    
                    
                    Button {
                        saveCode()
                    } label: {
                        Image(systemName: "checkmark.circle")
                            .font(.title2.bold())
                            .foregroundColor(.white)
                    }.padding(.trailing, 50)
                    
                    Button {
                        withAnimation(.easeInOut(duration: 0.5)) {
                            isShowingCodeInfo.toggle()
                        }
                    } label: {
                        Image(systemName: isShowingCodeInfo ? "info.circle.fill" : "info.circle")
                            .font(.title2.bold())
                            .foregroundColor(.white)
                    }
                    
                    
                }
                .padding()
                
                // Code Editor
                HStack {
                    // Code
                    VStack {
                        
                        HighlightrTextView(text: $objectEntity.stringCode)
                            .cornerRadius(20)
                            .padding(.horizontal)
                        
                        
                    }.padding(.vertical)
                    
                    VStack {
                        GeometryReader { proxy in
                            ScrollView(.vertical, showsIndicators: false) {
                                
                                // Context
                                Text("About this :")
                                    .font(.title3.bold())
                                    .foregroundColor(.white)
                                    .hAlign(.leading)
                                
                                Text("Here you can code (in Swift) the behavior of the object you want to modify.\nThe goal is to be able to learn while having fun coding with augmented reality.")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.9))
                                
                                // Thing to know
                                Text("Thing to know :")
                                    .font(.title3.bold())
                                    .foregroundColor(.white)
                                    .hAlign(.leading)
                                    .padding(.top)
                                
                                Text("The programming part is currently limited because programming in Swift with Swift is complicated in this context. So some Swift commands or instructions may not work because the goal was not to rebuild Swift but rather to learn in a playful way.")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.9))
                                
                                // Commands
                                Text("Commands & instruction available :")
                                    .font(.title3.bold())
                                    .foregroundColor(.white)
                                    .hAlign(.leading)
                                    .padding(.top)
                                
                                VStack {
                                    Text("- var ... = ...  (Any)")
                                        .hAlign(.leading)
                                    Text("- var ... = ... + ...  (Double)")
                                        .hAlign(.leading)
                                    Text("- \(objectEntity.name).description = ...  (String)")
                                        .hAlign(.leading)
                                    Text("- \(objectEntity.name).showInfo(title: ..., info: ...  (String)")
                                        .hAlign(.leading)
                                    Text("- \(objectEntity.name).moveTo(x: ..., y: ..., z: ...)  (Double)")
                                        .hAlign(.leading)
                                    Text("- \(objectEntity.name).playAnimation(animationNumber: ...) (Int)")
                                        .hAlign(.leading)
                                }.foregroundColor(.white.opacity(0.9))
                                    .font(.caption)
                                    .hAlign(.leading)
                                
                                
                                // Animations
                                let listAnimation = objectEntity.entity.availableAnimations
                                if !listAnimation.isEmpty {
                                Text("Animations available :")
                                    .font(.title3.bold())
                                    .foregroundColor(.white)
                                    .hAlign(.leading)
                                    .padding(.top)
                                
                                    ForEach(0...listAnimation.count - 1, id:\.self) { index in
                                        ScrollView(.horizontal, showsIndicators: false) {
                                            Text("\(index) : \(listAnimation[index].name ?? "Unknow animation")")
                                                .font(.caption)
                                                .foregroundColor(.white.opacity(0.9))
                                        }
                                    }
                                }
                                
                                
                                
                            }
                        }
                        .padding()
                        
                    }.frame(width: 300)
                    .background(Color.menuBg)
                    .cornerRadius(10)
                    .offset(x:isShowingCodeInfo ? 0 : 300)
                    
                    
                    
                }
            }
        }
        
        
    }
    
}

struct IDE_Previews: PreviewProvider {
    static var previews: some View {
        IDE(isShowingEditor: .constant(true), isShowingObjectInfo: .constant(true), arView: CustomARView(), objectFound: .constant(Object(id: "", name: "name", entity: ModelEntity(), anchorEntity: AnchorEntity())), objectEntity: Object(id: "", name: "Voiture", entity: ModelEntity(), anchorEntity: AnchorEntity()))
    }
}
