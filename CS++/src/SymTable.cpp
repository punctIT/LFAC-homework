#include "SymTable.h"
#include <filesystem>


using namespace std;

 std::string  SymTable::addVar(string* type, string*name,string *value ) {
    if (ids_var.count(*name)>0) {
        string error = "Variabila " + *name + " a fost declarata anterior";
        return error;
    }
    if(!var_exists(name).empty()){
        string error = "Variabila " + *name + " a fost declarata anterior";
        return error;
    }
    VarInfo var(type, name, value);
    ids_var[*name] = var; 
    return "";
}

std::string SymTable::addClass(string *name)
{
    if (ids_class.count(*name)>0) {
        string error = "Clasa " + *name + " a fost declarata anterior!";
        return error;
    }
    ClassInfo var( name);
    ids_class[*name] = var; 
    return "";
}

std::string SymTable::addFunct(string *type, string *name, vector<FuncParam> param)
{
    if (ids_fun.count(*name) > 0) {
        string error = "Functia " + *name + " a fost declarata anterior!";
        return error;
    }
    this->current_func_name = *name;
    FuncInfo var(type, name, param);
    ids_fun[*name] = var; 
    return "";
}

void SymTable::show_path(SymTable *tab)
{
    std::vector<string> tables;
    ofstream tabel(table_file_path.c_str(), ios::app);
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
    std::filesystem::create_directory("table_info");
    this->table_file_path = "table_info/tables.txt";
    if(p==nullptr){
        remove(table_file_path.c_str());
    }
}

void SymTable::updateFuncType(string *name, string *type, vector<string> pTypes, vector<string> pNames)
{
    if (ids_fun.count(*name) > 0) {
        vector<FuncParam> param;
        for(int i = 0; i < pTypes.size(); ++i){
            param.push_back(FuncParam{pTypes[i], pNames[i]});
        }
        ids_fun[*name].returnType = *type;
        ids_fun[*name].paramTypes = param;
    }
}

void SymTable::printVars() {
    ofstream tabel(table_file_path.c_str(), ios::app);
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
{   ofstream tabel(table_file_path.c_str(), ios::app);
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
{   ofstream tabel(table_file_path.c_str(), ios::app);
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

std::pair<std::string,std::string> SymTable::check_var(std::string *name)
{
    auto data = lookupVar(name);
    if(data == nullptr){
        std::string error = "Undeclared variab:";
        error += *name;
        return {error,""};
    }
    return {"",data->type};
}

std::pair<std::string,std::string> SymTable::check_fun(std::string *name)
{
    auto data = lookupFunc(name);
    if(data == nullptr){
        std::string error = "Undeclared func:";
        error += *name;
        return {error,""};
    }
    return {"",data->returnType};
}

std::string SymTable::check_class(std::string *name)
{
    auto data = lookupClass(name);
    if(data == nullptr){
        std::string error = "Undeclared class:";
        error += *name;
        return error;
    }
    return "";
}

std::pair<std::string,std::string> SymTable::check_class_var(std::string *var_name, std::string *field, vector<SymTable *> tables)
{
    auto data = lookupVar(var_name);
    if(data==nullptr){
        std::string error = "Undeclared var:";
        error += *var_name;
        return {error,""};
    }
    SymTable *class_table=nullptr;
    //std::cout<<data->type<<std::endl;
    for(auto table:tables){
        //std::cout<<table->name<<" ";
        if(("Class_"+data->type)==table->name){
            class_table=table;
        }
    }
    if(class_table==nullptr){
         return {"Ceva eroare , nu a gasit tipu de date in lista cu tabele",""};
    }
    if(!class_table->ids_var.count(*field)){
        std::string error = "Variable:";
        error += *var_name;
        error += " not found in class:";
        error += class_table->name;
        return {error,""};
    }
    return {"",class_table->ids_var[*field].type};
}

std::pair<std::string,std::string> SymTable::check_class_func(std::string *var_name, std::string *field, vector<SymTable *> tables)
{
     auto data = lookupVar(var_name);
    if(data==nullptr){
        std::string error = "Undeclared Func:";
        error += *var_name;
        return {error,""};
    }
    SymTable *class_table=nullptr;
    //std::cout<<data->type<<std::endl;
    for(auto table:tables){
        //std::cout<<table->name<<" ";
        if(("Class_"+data->type)==table->name){
            class_table=table;
        }
    }
    if(class_table==nullptr){
        return {"Ceva eroare , nu a gasit tipu de date in lista cu tabele",""};
    }
    if(!class_table->ids_fun.count(*field)){
        std::string error = "Func:";
        error += *var_name;
        error += " not found in class:";
        error += class_table->name;
         return {error,""};
    }
    return {"",class_table->ids_fun[*field].returnType};
}

string SymTable::call_func(string *name, vector<string> param_types)
{
    auto functie = lookupFunc(name);
    if(functie==nullptr){
        string error = "Eroare la apelul functiei: Functia " + *name + " nu exista!";
        return error;
    }

    if(param_types.size()!=functie->paramTypes.size()){
        string error = "Functia " + *name + " accepta doar " + to_string(functie->paramTypes.size()) + " parametri!";
        return error;
    }

    if(param_types.size()==0){
        return "";
    }

    for(int i=0;i<functie->paramTypes.size();i++){
        string current_type = functie->paramTypes[i].type;
        if(param_types[i]!=current_type){
            string error = "Eroare la apelul functiei: Variabila de tipul " + param_types[i] + ", cand functia cere " + current_type + "!";
            return error;
        }
    }

    return "";

}

string SymTable::var_exists(string *name)
{
    SymTable *cpy = this->parent;
    while (cpy!=nullptr)
    {
        if(cpy->ids_var.count(*name)){
            string error = "Variabila " + *name + " a fost declarata anterior";
            return error;
        }
        cpy = cpy->parent;
    }
    
    return "";
    
}


SymTable *SymTable::getParent()
{
    return parent;
}

SymTable::~SymTable() {
    ids_fun.clear();
    ids_var.clear();
}











