//
//  MainPage.swift
//  SwiftChallenge
//
//  Created by Charles de Pluvié on 01/04/2023.
//

import SwiftUI
import Combine
import ARKit

struct MainPage: View {
    
    // MARK: View Properties
    @State private var showObjectList : Bool = true
    @State private var showInfoObject : Bool = false
    @State private var showCodeObject : Bool = false
    @State private var showAddObject : Bool = false
    
    // MARK: AR Properties
    @StateObject var arView = CustomARView()
    @State var objectFound : Object?
    
    func getAimingEntity() {
        guard let entityId = arView.findAimingObject() else {
            return
        }
        
        if let object = arView.entityList.first(where: {$0.id == entityId}) {
            if !object.firstRun {
                do {
                    var newObject = try ScriptInterpreter(object: object).executeScript()
                    if let objectIndex = arView.entityList.firstIndex(where: {$0.id == newObject.id}) {
                        newObject.firstRun = true
                        arView.entityList[objectIndex] = newObject
                        objectFound = newObject
                        withAnimation(.easeInOut(duration: 0.5)) {
                            showInfoObject = true
                        }
                    }
                } catch {
                    print("ERROR : \(error.localizedDescription)")
                }
            } else {
                objectFound = object
                withAnimation(.easeInOut(duration: 0.5)) {
                    showInfoObject = true
                }
            }
        }
        
    }
    
    var body: some View {
        
        ZStack {
            
            ARViewContainer(customARView: arView)
                .ignoresSafeArea()
                .overlay(alignment: .center, content: {
                    Image(systemName: "plus")
                        .font(.system(size: 30, weight: .light))
                })
                .onTapGesture {
                    getAimingEntity()
                }
            
            GeometryReader { proxy in
                
                if !showObjectList {
                    Button {
                        withAnimation(.easeInOut(duration: 0.5)) {
                            showObjectList.toggle()
                        }
                    } label: {
                        Image(systemName: "list.bullet.rectangle")
                            .font(.largeTitle)
                            .foregroundColor(.white)
                            .padding()
                    }
                }
                
                HStack {
                    
                    ObjectListMenu(showObjectList: $showObjectList,
                                   showInfoObject: $showInfoObject,
                                   showAddObject: $showAddObject,
                                   arView: arView,
                                   objectFound: $objectFound)
                    .frame(width: proxy.size.width/4)
                    .hAlign(.leading)
                    .shadow(radius: 10)
                    .offset(x: showObjectList ? 0 : -proxy.size.width/4)
                    Spacer()
                    ObjectInfoMenu(showInfoObject: $showInfoObject,
                                   showCodeObject: $showCodeObject,
                                   arView: arView,
                                   objectFound: $objectFound)
                    .frame(width: proxy.size.width/4)
                    .hAlign(.trailing)
                    .shadow(radius: 10)
                    .offset(x: showInfoObject ? 0 : proxy.size.width/4)
                }
                
            }
            
        }
        
        .overlay(alignment: .center) {
            if showAddObject {
                AddObjectView(showAddObject: $showAddObject)
                    .frame(width: 500)
                    .cornerRadius(20)
            }
            
        }
        .overlay(alignment: .top) {
            
            if arView.entityList.isEmpty && !showObjectList {
                Text("Click on the left button")
                    .font(.caption.bold())
                    .foregroundColor(.menuBg)
                    .background {
                        Rectangle()
                            .foregroundColor(.white)
                            .frame(width: 250, height: 25)
                            .cornerRadius(10)
                        
                    }
            } else if arView.entityList.isEmpty {
                Text("Add an object with the Add button")
                    .font(.caption.bold())
                    .foregroundColor(.menuBg)
                    .background {
                        Rectangle()
                            .foregroundColor(.white)
                            .frame(width: 250, height: 25)
                            .cornerRadius(10)
                        
                    }
            } else if !showInfoObject {
                Text("Aim at an object and tap the screen")
                    .font(.caption.bold())
                    .foregroundColor(.menuBg)
                    .background {
                        Rectangle()
                            .foregroundColor(.white)
                            .frame(width: 250, height: 25)
                            .cornerRadius(10)
                    }
            }
            
        }
        
    }
}

struct ObjectInfoMenu: View {
    
    //MARK: View Properties
    @Binding var showInfoObject : Bool
    @Binding var showCodeObject : Bool
    @State var objectName : String = ""
    @FocusState var objectNameIsFocused : Bool
    
    //MARK: Data Properties
    @ObservedObject var arView : CustomARView
    @Binding var objectFound : Object?
    
    func saveEntity() {
        guard let object = objectFound else {
            return
        }
        
        if let indexEntity = arView.entityList.firstIndex(where:{$0.id == objectFound?.id}) {
            arView.entityList.remove(at: indexEntity)
            arView.entityList.append(object)
        }
    }
    
    var body: some View {
        if let object = objectFound {
            GeometryReader { proxy in
                VStack {
                    HStack {
                        Button {
                            withAnimation(.easeInOut(duration: 0.5)) {
                                showInfoObject.toggle()
                            }
                        } label: {
                            Image(systemName: "xmark.circle")
                                .font(.largeTitle)
                                .foregroundColor(.white)
                        }
                        
                        Spacer()
                        
                        TextField(object.name, text: $objectName)
                            .font(.title.bold())
                            .foregroundColor(.white)
                            .padding(.horizontal)
                            .focused($objectNameIsFocused)
                            .onChange(of: objectNameIsFocused) { _ in
                                if !objectNameIsFocused {
                                    objectFound?.name = objectName
                                    saveEntity()
                                    objectName = ""
                                }
                            }
                        
                    }.padding(.vertical)
                    
                    // Add Entity info
                    ScrollView(.vertical, showsIndicators: true) {
                        
                        if !object.description.isEmpty {
                            Text("Description :")
                                .font(.callout.bold())
                                .foregroundColor(.secondMenuBg)
                                .hAlign(.leading)
                            
                            Text(object.description)
                                .font(.callout)
                                .foregroundColor(.white)
                                .hAlign(.leading)
                        }
                        
                        ForEach(object.moreInfo.keys.sorted(), id:\.self) { key in
                            VStack {
                                Text(key)
                                    .foregroundColor(.secondMenuBg)
                                    .font(.callout)
                                    .hAlign(.leading)
                                    .padding(.top)
                                
                                Text(object.moreInfo[key] ?? "Unknow")
                                    .foregroundColor(.white)
                                    .font(.callout)
                                    .hAlign(.leading)
                            }
                        }
                        
                    }
                    
                    Spacer()
                    
                    HStack (spacing:50) {
                        Button {
                            
                            showCodeObject = true
                            //arView.session.pause()
                            
                        } label: {
                            Text("Edit Code")
                                .font(.title3.bold())
                                .foregroundColor(.menuBg)
                                .background {
                                    Rectangle()
                                        .frame(width: proxy.size.width/2.8, height: 40)
                                        .foregroundColor(.white)
                                        .cornerRadius(9)
                                }
                        }.fullScreenCover(isPresented: $showCodeObject) {
                            IDE(isShowingEditor: $showCodeObject,
                                isShowingObjectInfo: $showInfoObject,
                                arView: arView,
                                objectFound : $objectFound,
                                objectEntity: object)
                        }
                        
                        
                        Button {
                            do {
                                let newObject = try ScriptInterpreter(object: object).executeScript()
                                if let objectIndex = arView.entityList.firstIndex(where: {$0.id == newObject.id}) {
                                    arView.entityList[objectIndex] = newObject
                                    objectFound = arView.entityList[objectIndex]
                                }
                                
                            } catch {
                                print("ERROR : \(error.localizedDescription)")
                            }
                        } label: {
                            HStack {
                                Text("Run")
                                Image(systemName: "figure.walk.motion")
                            }
                            .font(.title3.bold())
                            .foregroundColor(.menuBg)
                            .background {
                                Rectangle()
                                    .frame(width: proxy.size.width/2.8, height: 40)
                                    .foregroundColor(.white)
                                    .cornerRadius(9)
                            }
                        }
                    }
                    .padding(.vertical)
                    
                }.padding(.horizontal)
                
            }.background(Color.menuBg)
        } else {
            Color.menuBg
        }
    }
}

struct ObjectListMenu: View {
    
    // MARK: View Properties
    @Binding var showObjectList : Bool
    @Binding var showInfoObject : Bool
    @Binding var showAddObject : Bool
    
    @State var showDeleteAlert : Bool = false
    
    //MARK: Data Properties
    @ObservedObject var arView : CustomARView
    
    @Binding var objectFound : Object?
    
    var body: some View {
        GeometryReader { proxy in
            VStack {
                HStack {
                    
                    Text("List of Objects")
                        .foregroundColor(.white)
                        .font(.title2.bold())
                        .hAlign(.leading)
                    
                    Spacer()
                    
                    Button {
                        withAnimation(.easeInOut(duration: 0.5)) {
                            showObjectList.toggle()
                        }
                    } label: {
                        Image(systemName: "list.bullet.rectangle")
                            .font(.largeTitle)
                            .foregroundColor(.white)
                    }
                    
                }.padding()
                
                // List of entity
                if !arView.entityList.isEmpty {
                    List {
                        ForEach(arView.entityList) { entity in
                            Button {
                                if !entity.firstRun {
                                    do {
                                        var newObject = try ScriptInterpreter(object: entity).executeScript()
                                        if let objectIndex = arView.entityList.firstIndex(where: {$0.id == newObject.id}) {
                                            arView.entityList[objectIndex] = newObject
                                            newObject.firstRun = true
                                            objectFound = newObject
                                            withAnimation(.easeInOut(duration: 0.5)) {
                                                showInfoObject = true
                                            }
                                        }
                                    } catch {
                                        print("ERROR : \(error.localizedDescription)")
                                    }
                                } else {
                                    objectFound = entity
                                    withAnimation(.easeInOut(duration: 0.5)) {
                                        showInfoObject = true
                                    }
                                }
                            } label: {
                                HStack {
                                    Text("\(entity.name)")
                                    Spacer()
                                    Image(systemName: "chevron.right.circle")
                                }.foregroundColor(.white)
                            }.swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button {
                                    ARManager.shared.actionStream.send(.deleteEntity(object: entity))
                                    if let entityFound = objectFound?.entity {
                                        if entity.entity.id == entityFound.id {
                                            withAnimation(.easeInOut(duration: 0.5)) {
                                                showInfoObject = false
                                            }
                                        }
                                    }
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                
                            }
                            
                        }.listRowBackground(Color.secondMenuBg)
                    }.scrollContentBackground(.hidden)
                    
                } else {
                    Spacer()
                    
                    Text("You have no object")
                        .font(.caption.bold())
                        .foregroundColor(.white)
                }
                Spacer()
                
                HStack {
                    Button {
                        showDeleteAlert = true
                    } label: {
                        Image(systemName: "trash.circle")
                            .font(.title.bold())
                            .foregroundColor(.white)
                            .padding(.vertical)
                            .padding(.leading, 50)
                            .padding(.trailing, 50)
                    }
                    .alert(isPresented:$showDeleteAlert) {
                        Alert(title: Text("Delete all objects"), message: Text("Are you sure you want to delete all objects? \nAll changes will be lost..."), primaryButton: Alert.Button.default(Text("Delete"), action: {
                            ARManager.shared.actionStream.send(.deleteAllEntity)
                            showInfoObject = false
                        }), secondaryButton: Alert.Button.cancel(Text("Cancel")))
                    }
                    
                    Button {
                        withAnimation(.easeInOut(duration: 0.5)) {
                            showAddObject = true
                        }
                    } label: {
                        HStack {
                            Text("Add")
                            
                            Image(systemName: "plus.circle")
                        }.font(.title3.bold())
                            .foregroundColor(.menuBg)
                            .padding(.vertical)
                            .background {
                                Rectangle()
                                    .frame(width: proxy.size.width/2, height: 40)
                                    .foregroundColor(.white)
                                    .cornerRadius(9)
                            }
                    }
                    
                    Spacer()
                }
            }
        }.background(Color.menuBg)
    }
}

struct MainPage_Previews: PreviewProvider {
    static var previews: some View {
        MainPage()
    }
}
