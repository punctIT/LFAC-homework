#include <iostream>
#include <map>
#include <string>
#include <vector>
using namespace std;

class VarInfo {
    public:
    string type;
    string name; 

    VarInfo() {}

    VarInfo(string* type, string* name) : type(*type), name(*name) {} 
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
    public:
    SymTable(string n, SymTable* p = nullptr) : name(n), parent(p) {}
    bool existsId(string* s);
    void addVar(string* type, string* name );
    void addFunct(string* type, string* name );
    void printVars();
    void printFunc();
    ~SymTable();
};






