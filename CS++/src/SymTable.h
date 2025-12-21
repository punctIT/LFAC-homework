#include <iostream>
#include <map>
#include <string>
#include <vector>
#include <fstream>
#include <stdio.h>

using namespace std;

class VarInfo {
    public:
    string type;
    string name;
    string value; 
    VarInfo() {}
    VarInfo(string* t, string* n, string* v = nullptr) {
        if (t) type = *t;
        if (n) name = *n;
        if (v != nullptr) {
            value = *v;
        } else {
            value = "not_initialized"; 
        }
    }
};

struct FuncParam {
    string type;
    string name;
};

class FuncInfo {
public:
    string returnType;
    string name; 
    vector<FuncParam> paramTypes;
    FuncInfo() {}
    FuncInfo(string* type, string* name,vector<FuncParam> paramTypes) : returnType(*type), name(*name),paramTypes(paramTypes) {} 
};
class ClassInfo {
public:
    string name; 
    ClassInfo() {}
    ClassInfo(string* name) : name(*name) {} 
};


class SymTable {
    SymTable* parent;
    map<string, VarInfo> ids_var;
    map<string, FuncInfo> ids_fun;
    map<string, ClassInfo> ids_class;
    string name;
    string current_func_name;  
    string table_name;
    
public:  
    SymTable(string n, SymTable* p = nullptr);
    void updateFuncType(string* type, vector<string> pTypes, vector<string> pNames);
    SymTable * getParent();
    std::string addVar(string* type, string* name, string *value=nullptr);
    std::string addClass(string* name);
    std::string addFunct(string* type, string* name, vector<FuncParam> param);
    void show_path(SymTable *tab);
    void printVars();
    VarInfo* lookupVar(string* nume);
    void printFunc();
    FuncInfo* lookupFunc(string* nume);
    void printClass();
    ClassInfo* lookupClass(string* nume);
    ~SymTable();
};





