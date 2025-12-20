#include "SymTable.h"


using namespace std;

 std::string  SymTable::addVar(string* type, string*name,string *value ) {
    if (ids_var.count(*name)>0) {
        return "Variable already defined";
    }
    VarInfo var(type, name, value);
    ids_var[*name] = var; 
    return "";
}

std::string SymTable::addFunct(string *type, string *name)
{
    if (ids_fun.count(*name)>0) {
        return "Function already defined";
    }
    this->f_name=name;
    FuncInfo var(type, name);
    ids_fun[*name] = var; 
    return "";
}

void SymTable::updateFuncType(string *type)
{
    FuncInfo var(type, this->f_name);
    ids_fun[*this->f_name] = var; 
}



void SymTable::printVars() {
    for (const pair<string, VarInfo>& v : ids_var) {
        cout << "name: " << v.first << " type:" << v.second.type<<" value: "<<v.second.value << endl; 
    }
}

void SymTable::printFunc()
{
    for (const pair<string, FuncInfo>& v : ids_fun) {
        cout << "name: " << v.first << " type:" << v.second.returnType << endl; 
    }
}

SymTable *SymTable::getParent()
{
    return parent;
}

SymTable::~SymTable() {
    ids_fun.clear();
    ids_var.clear();
}











