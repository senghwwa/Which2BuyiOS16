//
//  UOMDataModel.swift
//  Which2Buy
//
//  Created by Seng Hwa on 04/09/2020.
//  Copyright © 2020 Seng Hwa. All rights reserved.
//
//  Defines UOMDataModelClass
//  This relies on the UOMData JSON for the uom data used in this app
//  Provides a function to load this data
//  Povides a function to extract a list of unique 'first' uom's
//  Utilised by ContentView.swift for its UI content and UI interactions
//  Improves upon the previously hardcode logic
//  Weakness is lack of error trapping if there is failure with the data

import Foundation

class UOMDataModelClass {
    
    // This struct defines the structure of the data in the UOMData.json file
    struct UOMDataModel: Hashable, Codable, Identifiable {
        var id: Int
        var firstUom: String
        var secondUom: String
        var category: String
        var conversion: Double
    }
        
    // Retrieve JSON data from file
    func LoadUomJSONData() -> [UOMDataModel] {
        var loadedUomList: [UOMDataModel] = []
        do {
            let url = Bundle.main.url(forResource: "UOMData", withExtension: "json")!
            let data = try Data(contentsOf: url)
            
            loadedUomList = try JSONDecoder().decode([UOMDataModel].self, from: data)
        }
        catch {
            print(error)
        }

        return loadedUomList
    }

    // Retrieve unique list of first/primary unit of measures. Consider deprecating this and put in ContentView
    func LoadFirstUomList() -> [String] {
        var firstUomList: [String] = []
        
        for uom in LoadUomJSONData() {
            firstUomList.append(uom.firstUom)
        }
        
        let firstUomSet = Set(firstUomList)
        
        firstUomList = Array(firstUomSet).sorted()

        return firstUomList
    }
    
    // Retrieve unique list of UOM categories
    func LoadUomCategories() -> [String] {
        var categoryList: [String] = []
        
        for uom in LoadUomJSONData() {
            categoryList.append(uom.category)
        }
        
        let categorySet = Set(categoryList)
        
        categoryList = Array(categorySet).sorted()
                
        return categoryList
    }
    
    // Retrieve unique list of first/primary unit of measures based on Category chosen
    func LoadFirstUomList2(chosenCategory: String) -> [String] {
        var firstUomList: [String] = []
        
        for uom in LoadUomJSONData() {
            if uom.category == chosenCategory {
                firstUomList.append(uom.firstUom)
            }
        }
        
        let firstUomSet = Set(firstUomList)
        
        firstUomList = Array(firstUomSet).sorted()

        return firstUomList
    }
    
}
