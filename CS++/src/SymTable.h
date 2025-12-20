#include <iostream>
#include <map>
#include <string>
#include <vector>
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

class FuncInfo {
public:
    string returnType;
    string name; 
    vector<string> paramTypes;
    FuncInfo() {}
    FuncInfo(string* type, string* name) : returnType(*type), name(*name) {} 
};


class SymTable {
    SymTable* parent;
    map<string, VarInfo> ids_var;
    map<string, FuncInfo> ids_fun;
    string name;
    string *f_name;
    public: 
   
    SymTable(string n, SymTable* p = nullptr) : name(n), parent(p) {}
    void set_name(string *name);
    void updateFuncType(string* type);
    SymTable * getParent();

    std::string addVar(string* type, string* name,string *value=nullptr);
    std::string addFunct(string* type, string* name );

    void printVars();
    void printFunc();
  
    ~SymTable();
};






