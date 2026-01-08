#include "AST.h"
#include "SymTable.h"

extern vector<SymTable*> tables; 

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

std::string ASTNode::check_retType(FuncInfo* func, ASTNode *expr)
{
    if(func->returnType!=expr->type){
        string error = "Error: functia " + func->name + " poate returna doar elemente de tip " + func->returnType;
        return error; 
    }
    return "";
}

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

    if (op == "+")
    {
        if (this->type == "cash")
            return Value(v1.iVal + v2.iVal);
        if (this->type == "elo")
            return Value(v1.fVal + v2.fVal);
        if (this->type == "nametag")
        {
            string rtrn = v1.sVal + v2.sVal;
            return Value(rtrn);
        }
    }
    else if (op == "*")
    {
        if (this->type == "cash")
            return Value(v1.iVal * v2.iVal);
        if (this->type == "elo")
            return Value(v1.fVal * v2.fVal);
    }
    else if (op == "/")
    {
        if (this->type == "cash")
        {
            if (v2.iVal == 0)
            {
                cout << "Eroare! Impartirea la 0 este imposibila!\n";
                return Value();
            }
            return Value(v1.iVal / v2.iVal);
        }
        if (this->type == "elo")
        {
            if (v2.fVal == 0.0f)
            {
                cout << "Eroare! Impartirea la 0 este imposibila!\n";
                return Value();
            }
            return Value(v1.fVal / v2.fVal);
        }
    }
    else if (op == "-")
    {
        if (this->type == "cash")
            return Value(v1.iVal - v2.iVal);
        if (this->type == "elo")
            return Value(v1.fVal - v2.fVal);
    }
    else if (op == "%")
    {
        if (this->type == "cash")
        {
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

FloatNode::FloatNode(string value)
{
    this->value = value;
    type = "elo";
}
Value FloatNode::evaluate()
{
    return Value(stof(value));
}

BoolNode::BoolNode(string value)
{
    this->value = value;
    type = "flag";
}
Value BoolNode::evaluate()
{
    if (value == "Alive")
    {
        return Value(true);
    }
    return Value(false);
}

StrNode::StrNode(string value)
{
    this->value = value.substr(1, value.size() - 2);
    type = "nametag";
}

Value StrNode::evaluate()
{
    return Value(value);
}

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

Value IdNode::evaluate()
{
    VarInfo *info = scope->lookupVar(&name);
    if (info)
    {
        return info->val;
    }
    return Value();
}

Value ClassFieldNode::evaluate()
{
    string targetTableName = "Class_" + this->className;
    for (auto table : tables) 
    {
        if (table->name == targetTableName)
        {
            if (table->ids_var.count(fieldName))
            {
                return table->ids_var[fieldName].val;
            }
        }
    }
    return Value();
}

Value AssignmentNode::evaluate()
{
    Value v = rightSide->evaluate();
    //cout << "[DEBUG] Atribui " << id << " valoarea: " << v.get_string();
    //cout << endl;
    scope->updateVarValue(id, v);
    return v;
}

Value CallNode::evaluate() {
    FuncInfo* info = scope->lookupFunc(&funcName);
    if (!info) return Value();
    SymTable* funcTable = nullptr;
    for (auto t : tables) {
        if (t->name == "Function_" + funcName) {
            funcTable = t;
            break;
        }
    }

    if (funcTable) {
       
        for (size_t i = 0; i < args.size() && i < info->paramTypes.size(); ++i) {
            Value valArg = args[i]->evaluate();
            vector<FuncParam> param;
            // cout << "[DEBUG] Parametru " << info->paramTypes[i].name 
            //      << " primește:  " << valArg.get_string() << endl;
            funcTable->updateVarValue(info->paramTypes[i].name, valArg); 
        }

        Value res;
        for (ASTNode* instr : info->body) {
            if (instr) res = instr->evaluate();
        }
        return res;
    }
    return Value();
}

Value ReturnNode::evaluate() {
    return expression->evaluate();
}


Value ClassAssignmentNode::evaluate()
{
    Value v = rightSide->evaluate();
    VarInfo* objInfo = scope->lookupVar(&objName);
    
    if (objInfo) {
        string targetTableName = "Class_" + objInfo->type;
        for (auto table : tables) 
        {
            if (table->name == targetTableName)
            {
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

Value ClassMethodCallNode::evaluate() {
    VarInfo* objInfo = scope->lookupVar(&objName);
    
    if (!objInfo) {
        cout << "Runtime Error: Object " << objName << " not found!" << endl;
        return Value();
    }
    string targetTableName = "Class_" + objInfo->type;
    SymTable* classTable = nullptr;
    for (auto table : tables) {
        if (table->name == targetTableName) {
            classTable = table;
            break;
        }
    }

    if (!classTable) {
        cout << "Runtime Error: Class definition for " << objInfo->type << " not found!" << endl;
        return Value();
    }

    if (classTable->ids_fun.find(methodName) == classTable->ids_fun.end()) {
        cout << "Runtime Error: Method " << methodName << " not found in class " << objInfo->type << endl;
        return Value();
    }
    FuncInfo& method = classTable->ids_fun[methodName];
    Value retVal;
    for (ASTNode* node : method.body) {
        if (node != nullptr) {
            retVal = node->evaluate(); 
        }
    }
    
    return retVal;
}