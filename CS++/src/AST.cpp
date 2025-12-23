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

    if (op == "+")
    {
        if (this->type == "cash")
            return Value(v1.iVal + v2.iVal);
        if (this->type == "elo")
            return Value(v1.fVal + v2.fVal);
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