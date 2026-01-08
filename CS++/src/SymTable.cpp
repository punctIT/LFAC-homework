#include "SymTable.h"
#include <filesystem>


using namespace std;

std::string SymTable::addVar(string* type, string* name, Value val) {
    if (ids_var.count(*name) > 0 || !var_exists(name).empty()) {
        return "Variabila " + *name + " a fost declarata anterior";
    }
    ids_var[*name] = VarInfo(*type, *name, val);
    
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
    FuncInfo var(type, name, param);
    ids_fun[*name] = var; 
    return "";
}

void SymTable::printToFile(ofstream & out)
{
    SymTable *cpy = this;
    std::vector<std::string> names;
    while(cpy != nullptr){
        names.push_back(cpy->name);
        cpy = cpy->getParent();
    }

    out << "Scope: ";
    for(int i = names.size() - 1; i >= 0; i--){
        out << names[i];
        if(i > 0){
            out << " -> ";
        }
    }
    out << endl;

    if(!ids_var.empty()){
        out << "--- Variables ---" << endl;
        for (auto const& [name, info] : ids_var) {
            out << "  " << name << " : " << info.type << " = " << info.val.get_string() << std::endl;
        }
    }
    if(!ids_fun.empty()){
        out << "--- Functions ---" << endl;
        for (auto const& [name, info] : ids_fun) {
            out << "  " << name << " : " << info.returnType << " = " << info.val.get_string() << std::endl;
        }
    }
    if(!ids_class.empty()){
        out << "--- clases ---" << endl;
        for (auto const& [name, info] : ids_class) {
            out << "  " << name << " : " << info.name << std::endl;
        }
    }
}
SymTable::SymTable(string n, SymTable *p)
{
    this->name = n;
    this->parent = p;
}

void SymTable::updateFuncType(string *name, string *type, vector<string> pTypes, vector<string> pNames)
{
    if (ids_fun.count(*name) > 0) {
        vector<FuncParam> param;
        for(int i = 0; i < pTypes.size(); ++i){
            param.push_back(FuncParam{pTypes[i], pNames[i]});
        }
        auto& func = ids_fun[*name];
        func.returnType = *type;
        func.paramTypes = param;
    }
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

std::pair<std::string,VarInfo> SymTable::check_var(std::string *name)
{
    auto data = lookupVar(name);
    if(data == nullptr){
        std::string error = "Undeclared variab:";
        error += *name;
        return {error,VarInfo()};
    }
    return {"",*data};
}

std::pair<std::string,FuncInfo> SymTable::check_fun(std::string *name)
{
    auto data = lookupFunc(name);
    if(data == nullptr){
        std::string error = "Undeclared func:";
        error += *name;
        return {error,FuncInfo()};
    }
    return {"",*data};
}

std::pair<std::string,ClassInfo> SymTable::check_class(std::string *name)
{
    auto data = lookupClass(name);
    if(data == nullptr){
        std::string error = "Undeclared class:";
        error += *name;
        return {error,ClassInfo()};
    }
    return {"",*data};
}
void SymTable::updateVarValue(std::string name, Value newVal) {
    VarInfo* info = lookupVar(&name); 
    if (info) {
        info->val = newVal;
    }
}
std::pair<std::string,VarInfo> SymTable::check_class_var(std::string *var_name, std::string *field, vector<SymTable *> tables)
{
    auto data = lookupVar(var_name);
    if(data==nullptr){
        std::string error = "Undeclared var:";
        error += *var_name;
        return {error,VarInfo()};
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
         return {"Ceva eroare , nu a gasit tipu de date in lista cu tabele",*data};
    }
    if(!class_table->ids_var.count(*field)){
        std::string error = "Variable:";
        error += *var_name;
        error += " not found in class:";
        error += class_table->name;
        return {error,*data};
    }
    return {"", class_table->ids_var[*field]};
}

std::pair<std::string,FuncInfo> SymTable::check_class_func(std::string *var_name, std::string *field, vector<SymTable *> tables)
{
     auto data = lookupVar(var_name);
    if(data==nullptr){
        std::string error = "Undeclared Func:";
        error += *var_name;
        return {error,FuncInfo()};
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
        return {"Ceva eroare , nu a gasit tipu de date in lista cu tabele",FuncInfo()};
    }
    if(!class_table->ids_fun.count(*field)){
        std::string error = "Func:";
        error += *var_name;
        error += " not found in class:";
        error += class_table->name;
         return {error,FuncInfo()};
    }
    return {"",class_table->ids_fun[*field]};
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

string SymTable::has_return(FuncInfo* function)
{
    if((function->has_return==false) && function->returnType!="xen"){
        string err = "Functia nu returneaza nimic! ";
        return err;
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



string SymTable::call_method_check(string *objName, string *methodName, vector<string> param_types, vector<SymTable *> tables)
{
    auto result = check_class_func(objName, methodName, tables);
    if (!result.first.empty()) {
        return result.first;
    }
    FuncInfo functie = result.second;
    if(param_types.size() != functie.paramTypes.size()){
        string error = "Metoda " + *methodName + " din obiectul " + *objName + 
                       " accepta " + to_string(functie.paramTypes.size()) + " parametri, dar a primit " + 
                       to_string(param_types.size()) + "!";
        return error;
    }

    if(param_types.size() == 0){
        return "";
    }
    for(int i = 0; i < functie.paramTypes.size(); i++){
        string current_type = functie.paramTypes[i].type;
        if(param_types[i] != current_type){
            string error = "Eroare la apelul metodei " + *methodName + ": Parametrul " + to_string(i+1) + 
                           " este de tipul " + param_types[i] + ", dar functia cere " + current_type + "!";
            return error;
        }
    }

    return "";
}