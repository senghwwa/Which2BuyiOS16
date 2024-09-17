//
//  ContentView.swift
//  Which2BuyRebuild
//
//  Created by Seng Hwa on 09/10/2021.
//

//  Original is Which2Buy
//  ContentView.swift
//  Which2Buy
//
//  Created by Seng Hwa on 10/10/2020.
//  Copyright © 2020 Seng Hwa. All rights reserved.
//
//  23-05-2021 Version 0.1
//
//  27-05-2021 Improve first picker display by adding padding. Now top picker looks like bottom
//             Improve precision of calculation as gm to kg conversion can exceed 3 dp


import SwiftUI


struct ContentView: View {
    
    // Change the properties of the UI by overriding the properties of
    // UITableView and UISegmentControl
    // Still need to find out how to override the Form properties
    init() {
        
        UITableView.appearance().backgroundColor = .clear
        UITableViewCell.appearance().backgroundColor = .clear
        UISegmentedControl.appearance().selectedSegmentTintColor = .red
        UISegmentedControl.appearance().setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
        UISegmentedControl.appearance().setTitleTextAttributes([.foregroundColor: UIColor.red], for: .normal)
        
    }
    
    // Take note of the need to set an initial chosenCategory value
    
    @State private var isEditing = false
    
    @State private var categoryIndex = 0
    @State private var chosenCategory = "0-Weight"
    
    @State private var item1Amount = ""
    @State private var item1UnitIndex = 0
    @State private var item1Qty = ""
    @State private var unit1Price = ""
    @State private var item1Potency = ""
    
    @State private var item2Amount = ""
    @State private var item2UnitIndex = 0
    @State private var item2Qty = ""
    @State private var unit2Price = ""
    @State private var item2Potency = ""
    
    
    // Retrieve the entire uom data set for internal use
    // Makes use of the external class UOMDataModelClass in UOMDataModel.swift
    var uomData: [UOMDataModelClass.UOMDataModel] {
        return UOMDataModelClass().LoadUomJSONData()
    }
    
    // Load the categorty list from the data model
    var categoryList: [String] = UOMDataModelClass().LoadUomCategories()
    
    
    // Retrieve the first/primary list of uoms.
    //var packaging1Units = ["gm","ft","in","oz","kg","lb","lt","m","ml","mm"]
    var packaging1Units: [String] {
        let choice = UOMDataModelClass().LoadFirstUomList2(chosenCategory: chosenCategory)
        return choice
    }
    
    // Retrieve the secondary set of uoms based on the uom selected from the first list
    // May deprecate this call as the data we need is available in uomData
    // Logic required to trap out of bounds for the chosenUom as user changes category
    var packaging2Units: [String] {
        var chosenUoM = ""
        if item1UnitIndex >= packaging1Units.count {
            chosenUoM = packaging1Units[0]
        } else {
            chosenUoM = packaging1Units[item1UnitIndex]
        }
        var secondUomList: [String] = []
        
        for uom in uomData {
            if chosenUoM == uom.firstUom {
                secondUomList.append(uom.secondUom)
            }
        }
        
        let secondUomSet = Set(secondUomList)
        
        secondUomList = Array(secondUomSet).sorted()
        
        return secondUomList
    }
    
    // Retrieve the conversion factor based on the first and second uoms selected
    var conversionFactor: Double {
        let firstUoM = packaging1Units[item1UnitIndex]
        let secondUoM = packaging2Units[item2UnitIndex]
        var conversionFactor: Double = 1.0
        
        for uom in uomData {
            if firstUoM == uom.firstUom && secondUoM == uom.secondUom {
                conversionFactor = uom.conversion
            }
        }
        
        return conversionFactor
    }
    
    // Return factor to adjust item costs by
    // Returns 0 if one or more of the factors is invalid and both text values are not ""
    func UnitFactor(unitPotency1: String, unitPotency2: String) -> Double
    {
        if unitPotency1 == "" && unitPotency2 == "" {
            return 1.0
        } else {
            let unitPotency1Value = Double(unitPotency1) ?? 0.0
            let unitPotency2Value = Double(unitPotency2) ?? 0.0
            if unitPotency2Value > 0 {
                return unitPotency1Value / unitPotency2Value
            } else {
                return 0.0
            }
        }
    }
    
    // Calculate the price per unit, returning 0 if calculation throws an error
    // Returns value to 3 decimal places precision
    func ItemUnitCost(enteredAmount:String, enteredQty: String, itemConversionFactor: Double) -> Double {
        
        let itemAmountValue = Double(enteredAmount) ?? 0
        let itemQtyValue = Double(enteredQty) ?? 0
        var calculatedValue: Double = 0
        
        if itemQtyValue <= 0 || itemAmountValue <= 0 {
            calculatedValue = 0
        } else {
            calculatedValue = ((itemAmountValue / itemQtyValue) * itemConversionFactor)
            calculatedValue = round(calculatedValue * 10000) / 10000
        }
        
        return calculatedValue
        
    }
    
    
    // Use ItemUnitCost functions to calculate cost of first and second choices
    var item1UnitCost: Double {
        return ItemUnitCost(enteredAmount: item1Amount, enteredQty: item1Qty, itemConversionFactor: 1.0)
    }
    
    // Second ItemUnitCost is factored by the 'concentration'
    var item2UnitCost: Double {
        return ItemUnitCost(enteredAmount: item2Amount, enteredQty: item2Qty, itemConversionFactor: conversionFactor) * UnitFactor(unitPotency1: item1Potency, unitPotency2: item2Potency)
    }
    
    
    // Work out status of entries for all possible permutations
    var whichisCheaper: String {
        
        var outcome: String = ""
        
        if item1UnitCost == item2UnitCost && item1UnitCost == 0 {
            outcome = "Both zero"
        }
        if item1UnitCost == item2UnitCost && item1UnitCost > 0 {
            outcome = "Both equal"
        }
        if item1UnitCost > item2UnitCost && item2UnitCost == 0 {
            outcome = "First only"
        }
        if item2UnitCost > item1UnitCost && item1UnitCost == 0 {
            outcome = "Second only"
        }
        if item1UnitCost < item2UnitCost && item1UnitCost > 0 {
            outcome = "First"
        }
        if item1UnitCost > item2UnitCost && item2UnitCost > 0 {
            outcome = "Second"
        }
        
        return outcome
    }
    
    func concChanged(to value:String) {
        print ("abc")
    }
    
    // Main view
    var body: some View {
        
        // THIS BINDING MECHANISM IS USED TO MONITOR CHANGE IN PICKER CATEGORY SELECTION
        
        //  THIS IS THE BINDING MECHANISM USED TO MAKE CHANGE FROM WITHIN STRUCT BY MONITORING CHANGE
        //  OF UNIT OF MEASURE CATEGORY AND TO RE-SET FIRST AND SECOND UNT OF MEASURE INDICES
        let categorySelection = Binding<Int>(get: {
            return self.categoryIndex
        }, set: {
            // Callback goes here
            self.categoryIndex = $0
            self.item1UnitIndex = 0
            self.item2UnitIndex = 0
            chosenCategory = categoryList[categoryIndex]
        })
        
        //  THIS IS THE BINDING MECHANISM USED TO MAKE CHANGE FROM WITHIN STRUCT BY MONITORING CHANGE
        //  OF FIRST UNIT OF MEASURE AND TO THEN ALIGN SECOND UNIT OF MEASURE CORRESPONDINGLY
        let p = Binding<Int>(get: {
            return self.item1UnitIndex
        }, set: {
            // Callback goes here
            self.item1UnitIndex = $0
            self.item2UnitIndex = $0
        })
        
        
        //
        // Main form
        //
        ZStack {
            
            // Make everything red via a ZStack
            Color.red.edgesIgnoringSafeArea(.all)
                .opacity(0.88)
            
            // Format the rest of the UI
            VStack {
                // Title section
                Section {
                    Text("Which2Buy ?")
                        .font(Font.custom("Copperplate", size: 24))
                        .fontWeight(.heavy)
                        .foregroundColor(Color.white)
                    Text("Works out which item is the better value for money")
                        .font(Font.custom("Copperplate", size: 16))
                        //.fontWeight(.heavy)
                        .foregroundColor(Color.white)
                        //.padding(.bottom, -30.0)
                        .padding(.horizontal,5)
                }
                
                
                Form {
                    
                    // Everything stacked vertically
                    VStack {
                        
                        // Category pick
                        Section {
                            Picker("", selection: categorySelection) {
                                ForEach(0 ..< categoryList.count, id:\.self) {
                                    Text("\(String(self.categoryList[$0].dropFirst(2)))")
                                }
                            }
                            // Used .id property to force refresh of picker
                            .id(UUID())
                            .pickerStyle(SegmentedPickerStyle())
                            .shadow(radius: 9)
                            .hoverEffect(.lift)
                        
                        }
                        
                        // First item
                        // Using ZStack purely to set the background colour
                        ZStack {
                            switch whichisCheaper {
                            case "Both zero":
                                Color.white.opacity(0.0)
                            case "Both equal":
                                Color.green.opacity(0.1)
                            case "First only":
                                Color.green.opacity(0.1)
                            case "Second only":
                                Color.white.opacity(0.1)
                            case "First":
                                Color.green.opacity(0.1)
                            case "Second":
                                Color.red.opacity(0.1)
                            default:
                                Color.white.opacity(0.0)
                            }
                            
                            // Vertically stack the first and second item entries
                            VStack(alignment: .leading, spacing: -15.0) {
                                
                                // Display the result for first item
                                if UnitFactor(unitPotency1: item1Potency, unitPotency2: item2Potency) > 0 {
                                    if item1UnitCost > 0 {
                                        Text("Price is $\(item1UnitCost, specifier: "%.3f") per \(String(packaging1Units[item1UnitIndex].dropFirst(2))).")
                                            .fontWeight((whichisCheaper == "First only" || whichisCheaper == "First" || whichisCheaper == "Both equal") ? .heavy : .regular)
                                            .foregroundColor((whichisCheaper == "First only" || whichisCheaper == "First" || whichisCheaper == "Both equal") ? Color.green : Color.red)
                                            .padding(.bottom,10.0)
                                    } else {
                                        Text("Enter price and size. Choose unit.")
                                            .foregroundColor(Color.pink)
                                            .fontWeight(.medium)
                                            .padding(.bottom, 10.0)
                                    }
                                    
                                } else {
                                    Text("Check potency values.")
                                        .foregroundColor(Color.pink)
                                        .fontWeight(.medium)
                                        .padding(.bottom, 10.0)
                                }
                                
                                
                                HStack {
                                    VStack {
                                        TextField("Item price", text: $item1Amount)
                                            .keyboardType(.decimalPad)
                                        
                                        TextField("Item size", text: $item1Qty)
                                            .keyboardType(.decimalPad)
                                        TextField("Potency (Optional)", text: $item1Potency)
                                        { isEditing in self.isEditing = isEditing}
                                        onCommit: {
                                            item2Potency = item1Potency
                                        }
                                        .font(.body.italic())
                                        .foregroundColor(.red)
                                        .keyboardType(.decimalPad)
                                    }
                                    
                                    Picker("Unit", selection: p) {
                                        ForEach(0 ..< packaging1Units.count, id:\.self) {
                                            Text("\(String(self.packaging1Units[$0].dropFirst(2)))")
                                                .font(.caption)
                                                .fontWeight(.heavy)
                                        }
                                    }
                                    // Used .id property to force refresh of picker
                                    .id(UUID())
                                    .padding(.top, -20.0)
                                    .frame(width: 120.0, height: 100.0)
                                    .pickerStyle(WheelPickerStyle())
                                    .clipped()
                                    
                                }
                            }
                            .padding(.all, 3.0)
                        }
                        
                        // Create a line between the two items
                        Divider()
                        
                        // Second item
                        // Using ZStack purely to set the background colour
                        ZStack {
                            switch whichisCheaper {
                            case "Both zero":
                                Color.white.opacity(0.0)
                            case "Both equal":
                                Color.green.opacity(0.1)
                            case "First only":
                                Color.white.opacity(0.1)
                            case "Second only":
                                Color.green.opacity(0.1)
                            case "First":
                                Color.red.opacity(0.1)
                            case "Second":
                                Color.green.opacity(0.1)
                            default:
                                Color.white.opacity(0.0)
                            }
                            
                            VStack(alignment: .leading, spacing: -15.0) {
                                
                                // Display the result for second item
                                if UnitFactor(unitPotency1: item1Potency, unitPotency2: item2Potency) > 0 {
                                    if item2UnitCost > 0 {
                                        if item1UnitCost != item2UnitCost {
                                            Text("Price is $\(item2UnitCost, specifier: "%.3f") per \(String(packaging1Units[item1UnitIndex].dropFirst(2))).")
                                                .fontWeight((whichisCheaper == "First" || whichisCheaper == "First only") ? .regular : .heavy)
                                                .foregroundColor((whichisCheaper == "First" || whichisCheaper == "First only") ? Color.red : Color.green)
                                                .padding(.bottom,10.0)

                                        } else {
                                            Text("Equivalent in value")
                                                .foregroundColor(Color.green)
                                                .fontWeight(.heavy)
                                                .padding(.bottom,10.0)

                                        }
                                    } else {
                                        Text("Enter price and size. Choose unit.")
                                            .foregroundColor(Color.pink)
                                            .fontWeight(.medium)
                                            .padding(.bottom, 10.0)
                                    }
                                } else {
                                    Text("Check potency values.")
                                        .foregroundColor(Color.pink)
                                        .fontWeight(.medium)
                                        .padding(.bottom, 10.0)
                                }
                                
                                
                                HStack {
                                    VStack {
                                        TextField("Item price", text: $item2Amount)
                                            .keyboardType(.decimalPad)
                                        
                                        TextField("Item size", text: $item2Qty)
                                            .keyboardType(.decimalPad)
                                        
                                        TextField("Potency (Optional)", text: $item2Potency)
                                            .font(.body.italic())
                                            .foregroundColor(.red)
                                           .keyboardType(.decimalPad)
                                    }
                                    
                                    Picker("Unit", selection: $item2UnitIndex) {
                                        ForEach(0 ..< packaging2Units.count, id:\.self) {
                                            Text("\(String(self.packaging2Units[$0].dropFirst(2)))")
                                                .font(.caption)
                                                .fontWeight(.heavy)
                                        }
                                    }
                                    // Used .id property to force refresh of picker
                                    .id(UUID())
                                    .padding(.top, -20.0)
                                    .frame(width: 120.0, height: 100.0)
                                    .pickerStyle(WheelPickerStyle())
                                    .clipped()
                                }
                            }
                            .padding(.all, 3.0)
                        }
                    }
                }
                .padding(.all, 0.0)
                .font(.body)
            }
        }
    }
}


struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            ContentView()
        }
    }
}
