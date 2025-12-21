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

std::string SymTable::addClass(string *name)
{
    if (ids_class.count(*name)>0) {
        return "Class already defined";
    }
    ClassInfo var( name);
    ids_class[*name] = var; 
    return "";
}

std::string SymTable::addFunct(string *type, string *name, vector<FuncParam> param)
{
    if (ids_fun.count(*name) > 0) {
        return "Function already defined";
    }
    this->current_func_name = *name;
    FuncInfo var(type, name, param);
    ids_fun[*name] = var; 
    return "";
}

void SymTable::show_path(SymTable *tab)
{
    std::vector<string> tables;
    ofstream tabel(table_name.c_str(), ios::app);
    SymTable *cpy = tab;
    while(cpy->parent){
        tables.push_back(cpy->name);
        cpy=cpy->parent;
    }
    tables.push_back(cpy->name);
    for(int i=tables.size()-1;i>=0;i--){
        tabel<<tables[i];
        if(i!=0){
            tabel<<"-->";
        }
    }
    tabel<<endl;
}

SymTable::SymTable(string n, SymTable *p)
{
    this->name = n;
    this->parent = p;
    this->table_name = "../informatii/tables.txt";
    if(p==nullptr){
        remove(table_name.c_str());
    }
}

void SymTable::updateFuncType(string *type, vector<string> pTypes, vector<string> pNames)
{
    vector<FuncParam> param;
    for(int i = 0; i < pTypes. size(); ++i){
        param.push_back(FuncParam{pTypes[i], pNames[i]});
    }   
    FuncInfo var(type, &this->current_func_name, param); 
    ids_fun[this->current_func_name] = var; 
}


void SymTable::printVars() {
    ofstream tabel(table_name.c_str(), ios::app);
    tabel<<"VARIABLES: \n";
    show_path(this);
    for (const pair<string, VarInfo>& v : ids_var) {
        tabel << "name: " << v.first << " type:" << v.second.type<<" value: "<<v.second.value << endl; 
    }
    tabel<<std::endl;
}

VarInfo *SymTable::lookupVar(string* nume)
{   SymTable *cpy = this;
    while(cpy->parent){
        if(cpy->ids_var.count(*nume)){
            return &cpy->ids_var[*nume];
        }
        cpy=cpy->parent;
    }
    if(cpy->ids_var.count(*nume)){
        return &cpy->ids_var[*nume];
    }
    return nullptr;
}

void SymTable::printFunc()
{   ofstream tabel(table_name.c_str(), ios::app);
    tabel<<"FUNCTIONS: \n";
    show_path(this);
    for (const pair<string, FuncInfo>& v : ids_fun) {
        tabel << "name: " << v.first << " type:" << v.second.returnType << endl; 
    }
    tabel<<std::endl;
}

FuncInfo *SymTable::lookupFunc(string* nume)
{
    SymTable *cpy = this;
    while(cpy->parent){
        if(cpy->ids_fun.count(*nume)){
            return &cpy->ids_fun[*nume];
        }
        cpy=cpy->parent;
    }
    if(cpy->ids_fun.count(*nume)){
        return &cpy->ids_fun[*nume];
    }
    return nullptr;
}

void SymTable::printClass()
{   ofstream tabel(table_name.c_str(), ios::app);
    tabel<<"CLASSES: \n";
    show_path(this);
    for (const pair<string, ClassInfo>& v : ids_class) {
        tabel << "name: " << v.first <<endl;
    }
    tabel<< "\n";
   
}

ClassInfo *SymTable::lookupClass(string* nume)
{
    SymTable *cpy = this;
    while(cpy->parent){
        if(cpy->ids_class.count(*nume)){
            return &cpy->ids_class[*nume];
        }
        cpy=cpy->parent;
    }
    if(cpy->ids_class.count(*nume)){
        return &cpy->ids_class[*nume];
    }
    return nullptr;
}

SymTable *SymTable::getParent()
{
    return parent;
}

SymTable::~SymTable() {
    ids_fun.clear();
    ids_var.clear();
}











