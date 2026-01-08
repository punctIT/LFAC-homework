
#pragma once
#include <iostream>
#include <map>
#include <string>
#include <vector>
#include <fstream>
#include <stdio.h>
#include <utility>

#include "DataInfo.h"

using namespace std;





class SymTable {
    SymTable* parent;
   

    ClassInfo* lookupClass(string* nume);
    string var_exists(string *name);
    
public:  
    map<string, FuncInfo> ids_fun;
    map<string, VarInfo> ids_var;
    map<string, ClassInfo> ids_class;
    vector<ASTNode*> classInitInstructions;
    VarInfo* lookupVar(string* nume);
    FuncInfo* lookupFunc(string* nume);
    string name;
    SymTable(string n, SymTable* p = nullptr);
    void updateFuncType(string *name, string *type, vector<string> pTypes, vector<string> pNames);
    SymTable * getParent();
    std::string addVar(string* type, string* name,  Value val);
    std::string addClass(string* name);
    std::string addFunct(string* type, string* name, vector<FuncParam> param);

    void updateVarValue(std::string name, Value newVal);
    std::pair<std::string,VarInfo> check_var(std::string *name);
    std::pair<std::string,FuncInfo> check_fun(std::string *name);
    std::pair<std::string,ClassInfo> check_class(std::string *name);
    std::pair<std::string,VarInfo> check_class_var(std::string *var_name,std::string *field, vector<SymTable*>tables);
    std::pair<std::string,FuncInfo> check_class_func(std::string *var_name,std::string *field, vector<SymTable*>tables);
    
    string call_method_check(string *objName, string *methodName, vector<string> param_types, vector<SymTable *> tables);
    string call_func(string *name, vector<string> param_types);
    string has_return(FuncInfo* function);

    void printToFile(ofstream& out);
    ~SymTable();
};





