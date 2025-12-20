#include "SymTable.h"
using namespace std;

void SymTable::addVar(string* type, string*name) {
    VarInfo var(type, name);
    ids_var[*name] = var; 
}

void SymTable::addFunct(string *type, string *name)
{
    FuncInfo var(type, name);
    ids_fun[*name] = var; 
}

bool SymTable::existsId(string* var) {
    return ids_var.count(*var) > 0;  
}

void SymTable::printVars() {
    for (const pair<string, VarInfo>& v : ids_var) {
        cout << "name: " << v.first << " type:" << v.second.type << endl; 
    }
}

void SymTable::printFunc()
{
    for (const pair<string, FuncInfo>& v : ids_fun) {
        cout << "name: " << v.first << " type:" << v.second.returnType << endl; 
    }
}

SymTable::~SymTable() {
    ids_fun.clear();
    ids_var.clear();
}











