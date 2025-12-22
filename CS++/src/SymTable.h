#include <iostream>
#include <map>
#include <string>
#include <vector>
#include <fstream>
#include <stdio.h>
#include <utility>
using namespace std;


struct ExprResult {
    std::string text; 
    std::string type; 
    ExprResult(string txt, string typ) : text(txt), type(typ) {}
    static std::string check_type(ExprResult *expr1,ExprResult *expr2){
        if(expr1->type !=expr2->type){
               std::string err = "Error " ;
               err+=(expr1->type);
               err+=" and ";
               err+= (expr2->type)+" not the same type";
               return err;
          }
        return "";
    }
};

class VarInfo {
    public:
    string type;
    string name;
    string value; 
    string scope;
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
    
    string current_func_name;  
    string table_file_path;

    VarInfo* lookupVar(string* nume);
    FuncInfo* lookupFunc(string* nume);
    ClassInfo* lookupClass(string* nume);
    string var_exists(string *name);
    
public:  
    string name;
    SymTable(string n, SymTable* p = nullptr);
    void updateFuncType(string *name, string *type, vector<string> pTypes, vector<string> pNames);
    SymTable * getParent();
    std::string addVar(string* type, string* name, string *value=nullptr);
    std::string addClass(string* name);
    std::string addFunct(string* type, string* name, vector<FuncParam> param);

   
    std::pair<std::string,std::string> check_var(std::string *name);
    std::pair<std::string,std::string> check_fun(std::string *name);
    std::string check_class(std::string *name);
    std::pair<std::string,std::string> check_class_var(std::string *var_name,std::string *field, vector<SymTable*>tables);
    std::pair<std::string,std::string> check_class_func(std::string *var_name,std::string *field, vector<SymTable*>tables);
    string call_func(string *name, vector<string> param_types);

    void show_path(SymTable *tab);
    void printVars();
    void printFunc();
    void printClass();
    
    ~SymTable();
};





