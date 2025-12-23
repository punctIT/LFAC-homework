#include "AST.h"

void Value::print()
{
    if (type == INT)
        std::cout << iVal;
    else if (type == FLOAT)
        std::cout << fVal;
    else if (type == BOOL)
    {
        if (bVal)
        {
            std::cout << "ALIVE";
        }
        else
        {
            std::cout << "DEAD";
        }
    }
    else if (type == STRING)
        std::cout << sVal;
}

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

Value BinaryNode::evaluate()
{
    Value v1 = left->evaluate();
    Value v2 = right->evaluate();

    //cout<<"type is "<< this->type<<endl;
    //cout<<"op is "<<op<<endl;

    if (op == "+")
    {
        if (this->type == "cash")
            return Value(v1.iVal + v2.iVal);
        if (this->type == "elo")
            return Value(v1.fVal + v2.fVal);
        if (this->type == "nametag"){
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
    if (this->type == "cash"){
        if(v2.iVal==0){
            cout<<"Eroare! Impartirea la 0 este imposibila!\n";
            return Value();
        }
        return Value(v1.iVal / v2.iVal);
    }
    if (this->type == "elo"){
        if(v2.fVal==0.0f){
            cout<<"Eroare! Impartirea la 0 este imposibila!\n";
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
    if (this->type == "cash"){
        if(v2.iVal==0){
            cout<<"Eroare! Modulul unui numar la 0 este nedefinit!\n";
            return Value();
        }
        return Value(v1.iVal % v2.iVal);
    }
    }

    else if (op == "==")
    {
    if (this->type == "cash")
        return Value(v1.iVal == v2.iVal);
    if (this->type == "elo")
        return Value(v1.fVal == v2.fVal);
    if (this->type == "nametag")
        return Value(v1.sVal == v2.sVal);
    if (this->type == "flag")
        return Value(v1.bVal == v2.bVal);
    }

    else if (op == "||")
    {
    if (this->type == "cash")
        return Value(v1.iVal || v2.iVal);
    if (this->type == "elo")
        return Value(v1.fVal || v2.fVal);
    if (this->type == "flag")
        return Value(v1.bVal || v2.bVal);
    }

    else if (op == "&&")
    {
    if (this->type == "cash")
        return Value(v1.iVal && v2.iVal);
    if (this->type == "elo")
        return Value(v1.fVal && v2.fVal);
    if (this->type == "flag")
        return Value(v1.bVal && v2.bVal);
    }

    else if (op == "<")
    {
    if (this->type == "cash")
        return Value(v1.iVal < v2.iVal);
    if (this->type == "elo")
        return Value(v1.fVal < v2.fVal);
    if (this->type == "flag")
        return Value(v1.bVal < v2.bVal);
    }

    else if (op == "<=")
    {
    if (this->type == "cash")
        return Value(v1.iVal <= v2.iVal);
    if (this->type == "elo")
        return Value(v1.fVal <= v2.fVal);
    if (this->type == "flag")
        return Value(v1.bVal <= v2.bVal);
    }

    else if (op == ">")
    {
    if (this->type == "cash")
        return Value(v1.iVal > v2.iVal);
    if (this->type == "elo")
        return Value(v1.fVal > v2.fVal);
    if (this->type == "flag")
        return Value(v1.bVal > v2.bVal);
    }

    else if (op == ">=")
    {
    if (this->type == "cash")
        return Value(v1.iVal >= v2.iVal);
    if (this->type == "elo")
        return Value(v1.fVal >= v2.fVal);
    if (this->type == "flag")
        return Value(v1.bVal >= v2.bVal);
    }

    else if (op == "!=")
    {
    if (this->type == "cash")
        return Value(v1.iVal != v2.iVal);
    if (this->type == "elo")
        return Value(v1.fVal != v2.fVal);
    if (this->type == "nametag")
        return Value(v1.sVal != v2.sVal);
    if (this->type == "flag")
        return Value(v1.bVal != v2.bVal);
    }
    
    // TO DO
    return Value();
}

Value FloatNode::evaluate()
{
    return Value(stof(value));
}

Value BoolNode::evaluate()
{
    if (value == "Alive")
    {
        return Value(true);
    }
    return Value(false);
}

Value StrNode::evaluate()
{
    return Value(value);
}

