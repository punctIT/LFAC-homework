#include "AST.h"
#include "SymTable.h"

extern vector<SymTable*> tables; 


// functie sa verificia daca tipusirle dintre doua asturi sunt la fel
std::string ASTNode::check_type(ASTNode *expr1, ASTNode *expr2)
{
    if (expr1->type != expr2->type)
    {
        std::string err = "Error ";
        err += (expr1->type);
        err += " and ";
        err += (expr2->type) + " not the same type";
        return err;
    }
    return "";
}
// functie sa verifice daca functia si functia retunata sunt la fel
// de acelasi tip
std::string ASTNode::check_retType(FuncInfo* func, ASTNode *expr)
{
    if(func->returnType!=expr->type){
        string error = "Error: functia " + func->name + " poate returna doar elemente de tip " + func->returnType;
        return error; 
    }
    return "";
}


//folosit pentru operatii 
// ia valoare adin stanga/ dreapta , iar in functie de operatoe face alucelel
BinaryNode::BinaryNode(string o, ASTNode *l, ASTNode *r, string t)
    : op(o), left(l), right(r)
{
    type = t;
}

Value BinaryNode::evaluate()
{
    Value v1 = left->evaluate();
    Value v2 = right->evaluate();

    // cout<<"type is "<< this->type<<endl;
    // cout<<"op is "<<op<<endl;

    if (op == "+"){
        if (this->type == "cash")
            return Value(v1.iVal + v2.iVal);
        if (this->type == "elo")
            return Value(v1.fVal + v2.fVal);
        if (this->type == "nametag"){
            string rtrn = v1.sVal + v2.sVal;
            return Value(rtrn);
        }
    }
    else if (op == "*"){
        if (this->type == "cash")
            return Value(v1.iVal * v2.iVal);
        if (this->type == "elo")
            return Value(v1.fVal * v2.fVal);
    }
    else if (op == "/"){
        if (this->type == "cash"){
            if (v2.iVal == 0){
                cout << "Eroare! Impartirea la 0 este imposibila!\n";
                return Value();
            }
            return Value(v1.iVal / v2.iVal);
        }
        if (this->type == "elo"){
            if (v2.fVal == 0.0f)
            {
                cout << "Eroare! Impartirea la 0 este imposibila!\n";
                return Value();
            }
            return Value(v1.fVal / v2.fVal);
        }
    }
    else if (op == "-"){
        if (this->type == "cash")
            return Value(v1.iVal - v2.iVal);
        if (this->type == "elo")
            return Value(v1.fVal - v2.fVal);
    }
    else if (op == "%"){
        if (this->type == "cash"){
            if (v2.iVal == 0)
            {
                cout << "Eroare! Modulul unui numar la 0 este nedefinit!\n";
                return Value();
            }
            return Value(v1.iVal % v2.iVal);
        }
    }

    else if (op == "==")
    {
        if (this->type == "cash"){
            return Value((bool)(v1.iVal == v2.iVal));
        }
        if (this->type == "elo"){
            return Value((bool)(v1.fVal == v2.fVal));
        }
        if (this->type == "nametag")
            return Value(v1.sVal == v2.sVal);
        if (this->type == "flag")
            return Value(v1.bVal == v2.bVal);
    }

    else if (op == "||")
    {
        if (this->type == "cash")
            return Value(v1.bVal || v2.bVal);
        if (this->type == "elo")
            return Value(v1.bVal || v2.bVal);
        if (this->type == "flag")
            return Value(v1.bVal || v2.bVal);
    }

    else if (op == "&&")
    {
        if (this->type == "cash")
            return Value(((bool)v1.bVal && (bool)v2.bVal));
        if (this->type == "elo")
            return Value((bool)v1.bVal && (bool)v2.bVal);
        if (this->type == "flag")
            return Value(v1.bVal && v2.bVal);
    }

    else if (op == "<")
    {
        if (this->type == "cash")
            return Value((bool)(v1.iVal < v2.iVal));
        if (this->type == "elo")
            return Value((bool)(v1.fVal < v2.fVal));
        if (this->type == "flag")
            return Value(v1.bVal < v2.bVal);
    }

    else if (op == "<=")
    {
        if (this->type == "cash")
            return Value((bool)(v1.iVal <= v2.iVal));
        if (this->type == "elo")
            return Value((bool)(v1.fVal <= v2.fVal));
        if (this->type == "flag")
            return Value(v1.bVal <= v2.bVal);
    }

    else if (op == ">")
    {
        if (this->type == "cash")
            return Value((bool)(v1.iVal > v2.iVal));
        if (this->type == "elo")
            return Value((bool)(v1.fVal > v2.fVal));
        if (this->type == "flag")
            return Value(v1.bVal > v2.bVal);
    }

    else if (op == ">=")
    {
        if (this->type == "cash")
            return Value((bool)(v1.iVal >= v2.iVal));
        if (this->type == "elo")
            return Value((bool)(v1.fVal >= v2.fVal));
        if (this->type == "flag")
            return Value(v1.bVal >= v2.bVal);
    }

    else if (op == "!=")
    {
        if (this->type == "cash"){
            return Value((bool)(v1.iVal != v2.iVal));
        }
        if (this->type == "elo"){
            return Value((bool)(v1.fVal != v2.fVal));
        }
        if (this->type == "nametag")
            return Value((bool)(v1.sVal != v2.sVal));
        if (this->type == "flag")
            return Value(v1.bVal != v2.bVal);
    }
    return Value();
}

//folosit la negatie 
UnaryNode::UnaryNode(string o, ASTNode *e, string t)
{
    this->expr = e;
    this->op = o;
    type = t;
}

Value UnaryNode::evaluate()
{
    Value expresie = this->expr->evaluate();
    if(op=="not"){
        if(type=="cash"){
        return Value(!expresie.bVal);
        }
        if(type=="flag"){
            //cout<<"Valoarea flag anterioara: "<<expresie.bVal<<endl;
            return Value(!expresie.bVal);
        }
        if(type=="elo"){
           // cout<<"Valoarea elo anterioara: "<<expresie.bVal<<endl;
            return Value(!expresie.bVal);
        }
        if(type=="nametag"){
            return Value(!expresie.bVal);
        }
    }
    return Value();
}
//nod de float, retunraeaza un float la evaluate
FloatNode::FloatNode(string value){
    this->value = value;
    type = "elo";
}
Value FloatNode::evaluate()
{
    return Value(stof(value));
}
//nod de tip bool , retunreaza un bool 
BoolNode::BoolNode(string value){
    this->value = value;
    type = "flag";
}
Value BoolNode::evaluate()
{
    if (value == "Alive"){
        return Value(true);
    }
    return Value(false);
}
//nod de tip string
StrNode::StrNode(string value)
{
    this->value = value.substr(1, value.size() - 2);
    type = "nametag";
}

Value StrNode::evaluate(){
    return Value(value);
}
//nod de tip int
IntNode::IntNode(string value)
{
    this->value = value;
    type = "cash";
}

Value IntNode::evaluate()
{
    return Value(stoi(value));
}

IdNode::IdNode(std::string n, std::string t, SymTable *s) : name(n), scope(s)
{
    type = t;
}


// nod de tip variabile
// cauta valoarea in tabelu curent symtable
Value IdNode::evaluate()
{
    VarInfo *info = scope->lookupVar(&name);
    if (info){
        return info->val;
    }
    return Value();
}


//nod de tip variabila din clasa
Value ClassFieldNode::evaluate(){
    //cauta numele clasei , si verifica daca exista o clasa cu numele asta
    string targetTableName = "Class_" + this->className;
    for (auto table : tables) {
        if (table->name == targetTableName){
            //verifica daca exista varibaila cu numele asta in clasa
            //definita
            if (table->ids_var.count(fieldName)){
                return table->ids_var[fieldName].val;
            }
        }
    }
    return Value();
}

//nodul de atribuire
//ce face , evalueaza expresia din stanga
//si baga valoarea in symtable
Value AssignmentNode::evaluate()
{
    Value v = rightSide->evaluate();
    //cout << "id " << id << " valoarea: " << v.get_string();
    //cout << endl;
    scope->updateVarValue(id, v);
    return v;
}


//asta e nodul pentru apel de functii care retunreaaza parametrii
Value CallNode::evaluate() {
    //inital ia inforamtiile despre functia apeltata
    FuncInfo* info = scope->lookupFunc(&funcName);
    if (!info) return Value();// in caz ca nu exista valoare default , *NU SE AJUNGE AICI CA SE FAC VERIFICARI IN GRAMATICA
    SymTable* funcTable = nullptr;
    //dupa cauta tabelul cu numele respectiv, al functiei
    // nu exista caz sa zice  in clase spre exemplu sa zicem prin reduere la absurt ca exista 2 clase cu aceasi fucntie
    //deoarce asta cauta doar pr functiile globale
    for (auto t : tables) {
        if (t->name == "Function_" + funcName) {
            funcTable = t;
            break;
        }
    }
    //daca a gasit un tabel cu numele functiei
    if (funcTable) {
        //parcurge parametrii si ii evaueaza 
        for (size_t i = 0; i < args.size() && i < info->paramTypes.size(); ++i) {
            Value valArg = args[i]->evaluate();
            vector<FuncParam> param;
            // cout << "[DEBUG] Parametru " << info->paramTypes[i].name 
            //      << " primește:  " << valArg.get_string() << endl;
            // la final dupa ce s au evaluat , se adauga / updateaza valorile in tabel, 
            //deoarce initial au valoare explicita
            funcTable->updateVarValue(info->paramTypes[i].name, valArg); 
        }
        //se parcug toate AST urile din functia respectiva si se evalueaza
        //adica orice asign, orice apel de funtie etc..
        Value res;
        for (ASTNode* instr : info->body) {
            if (instr) res = instr->evaluate();
        }
        return res;
    }
    return Value();
}

//pur si simplu retunreaza evaloare expresiei
// e un return  
// verificarile se fac in evaluate la fiecare exxpreie un sine
// e un fel de pod , dracu , adica ba , EU IS SMECHER , eu iti zic ca pleci ca ai treaba
// dar imi aduci salariul   , ceva de genu
Value ReturnNode::evaluate() {
    return expression->evaluate();
}

// aici e asignul pentru clase , adica variabielel din clase
// e asemenator ca la signtnul de sus
//doar ca se mai fac ceva verificari
Value ClassAssignmentNode::evaluate()
{
    //analog ca mai sus , ia vaaloare
    Value v = rightSide->evaluate();
    //se uita la inforamtiile despre variabile
    //ce ne intereseaza e tipu , (TIPU LA CLASE E FIX NUMELE CLASEI)
    VarInfo* objInfo = scope->lookupVar(&objName);
    
    if (objInfo) {
        //cauta tabelul cu numele clasei *Adica tipu
        string targetTableName = "Class_" + objInfo->type;
        for (auto table : tables) 
        {
            //in caz ca gaseste tabelu
            if (table->name == targetTableName)
            {
                //verifica caa existe variablia
                if (table->ids_var.count(fieldName)) {
                    table->updateVarValue(fieldName, v);
                    return v;
                } else {
                    cout << "Eroare: Campul " << fieldName << " nu exista in clasa " << targetTableName << endl;
                }
            }
        }
    } else {
        cout << "Eroare: Obiectul " << objName << " nu a fost gasit." << endl;
    }
    return Value();
}


// aici e cam o struto_camila
// e o combinatie de la callnode*adica cel de functie
//cu ce e mai sus unde se verifica ce se veriifca si la atruburi , daca exista etc..
Value ClassMethodCallNode::evaluate() {
    //ia informatiile despre var* Var ca var, adica prima parte inaitne de . 
    VarInfo* objInfo = scope->lookupVar(&objName);   
    if (!objInfo) {
        cout << "Runtime Error: Object " << objName << " not found!" << endl;
        return Value();
    }
    string targetClassTableName = "Class_" + objInfo->type;//analog , clasa
    SymTable* classTable = nullptr;
    //analog cauta clasa in tabel
    for (auto table : tables) {
        if (table->name == targetClassTableName) {
            classTable = table;
            break;
        }
    }

    if (!classTable) {
        cout << "Runtime Error: Class definition for " << objInfo->type << " not found!" << endl;
        return Value();
    }
    // in caz ca a gasit in tabelu clase metoda
    if (classTable->ids_fun.find(methodName) == classTable->ids_fun.end()) {
        cout << "Runtime Error: Method " << methodName << " not found in class " << objInfo->type << endl;
        return Value();
    }
    
    //aici ia informatiile despre metoda
    // gen ce parametrii , tipuri etc

    FuncInfo& method = classTable->ids_fun[methodName];
    SymTable* methodScope = nullptr;
    string targetMethodTableName = "Function_" + methodName; 
    //aici cauta in clasa tabelu metodei , sa stie ce var existe
    for(auto table : tables) {
        if (table->name == targetMethodTableName && table->getParent() == classTable) {
             methodScope = table;
             break;
        }
    }
    //aici in caz ca nu s a gasit
    if (!methodScope) {
         cout << "Error: Internal Scope for method " << methodName << " not found." << endl;
         return Value();
    }
    //aici da eval la parametrii , 
    //cand se apeleaza funtie 
    //exemplur trunuval  ana.are(1-1); evalueaza 1- 1
    //si da update in tabel
    for (size_t i = 0; i < params.size() && i < method.paramTypes.size(); ++i) {
        Value valArg = params[i]->evaluate(); 
        methodScope->updateVarValue(method.paramTypes[i].name, valArg);
    }

    //si iar analog , evaloarea tot ce e in funtia aia
    //orice print , etc 
    Value retVal;
    for (ASTNode* node : method.body) {
        if (node != nullptr) {
            retVal = node->evaluate(); 
        }
    }
    
    return retVal;
}