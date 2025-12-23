#pragma once 
#include <string>
#include <iostream>
using namespace std;


enum DataType { INT, FLOAT, BOOL, STRING, NONE };

struct Value {
    DataType type;
    int iVal;
    float fVal;
    bool bVal;
    std::string sVal;

    Value(int v) : type(INT), iVal(v) {}
    Value(float v) : type(FLOAT), fVal(v) {}
    Value(bool v) : type(BOOL), bVal(v) {}
    Value(std::string v) : type(STRING), sVal(v) {}
    Value() : type(NONE) {}
    void print() ;
};

class ASTNode {
public:
    string text;
    string type;
    virtual Value evaluate() = 0; 
    static std::string check_type(ASTNode *expr1,ASTNode *expr2);
};

class IntNode : public ASTNode {
    std::string value;
public:
    IntNode(string value) {
        this->value=value;
        type="cash";
    }
    Value evaluate() override {
        return Value(stoi(value));
    }
};

class FloatNode : public ASTNode {
    std::string value;
public:
    FloatNode(string value) {
        this->value=value;
        type="elo";
    }
    Value evaluate() override {
        return Value(stof(value));
    }
};
class BoolNode : public ASTNode {
    std::string value;
public:
    BoolNode(string value) {
        this->value=value;
        type="flag";
    }
    Value evaluate() override {
        if(value=="Alive"){
            return Value(true);
        }
        return Value(false);
    }
};

class StrNode : public ASTNode {
    std::string value;
public:
    StrNode(string value) {
        this->value=value;
        type="nametag";
    }
    Value evaluate() override {
       return Value(value);
    }
};

class IdNode : public ASTNode {
    std::string name;
public:
    IdNode(std::string n, std::string t) : name(n) { type = t; }
    Value evaluate() override {
        return Value(10);
    }
};

class BinaryNode : public ASTNode {
public:
    ASTNode *left, *right;
    string op;

    BinaryNode(string o, ASTNode* l, ASTNode* r, string t) 
        : op(o), left(l), right(r) {}

    Value evaluate() override {
        Value v1 = left->evaluate(); 
        Value v2 = right->evaluate();

        if (op == "+") {
            if (this->type == "cash") return Value(v1.iVal + v2.iVal);
            if (this->type == "elo") return Value(v1.fVal + v2.fVal);
        }
        // TO DO
        return Value();
    }
};