#pragma once 
#include <string>
#include <iostream>
using namespace std;


enum DataType { INT, FLOAT, BOOL, STRING, NONE, OTHER };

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
    static Value NEW(std::string type,std::string value);
    void print() const;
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
    Value evaluate() override ;
};
class BoolNode : public ASTNode {
    std::string value;
public:
    BoolNode(string value) {
        this->value = value;
        type="flag";
    }
    Value evaluate() override;
};

class StrNode : public ASTNode {
    std::string value;
public:
    StrNode(string value) {
        this->value=value.substr(1, value.size()-2);
        //FII ATENT LA ASTA! CHESTIA ASTA ELIMINA GHINIMELEL DIN STRING, NU CRED CA AR CAUZA PROBLEME, DAR IN CAZ CA APAR E BINE SA FIM PE FAZA!
        type="nametag";
    }
    Value evaluate() override ;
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
        : op(o), left(l), right(r) {
            type = t;
        }

    Value evaluate() override ;
};