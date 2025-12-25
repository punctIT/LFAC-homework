#pragma once 
#include <string>
#include <iostream>

#include "DataInfo.h"
#include "Value.h"
using namespace std;
class SymTable;



class ASTNode {
public:
    string text;
    string type;
    virtual Value evaluate() = 0; 
    static std::string check_type(ASTNode *expr1,ASTNode *expr2);
    static std::string check_retType(FuncInfo* func, ASTNode *expr);
};

class IntNode : public ASTNode {
    std::string value;
public:
    IntNode(string value);
    Value evaluate() override ;
};

class FloatNode : public ASTNode {
    std::string value;
public:
    FloatNode(string value);
    Value evaluate() override ;
};
class BoolNode : public ASTNode {
    std::string value;
public:
    BoolNode(string value) ;
    Value evaluate() override;
};

class StrNode : public ASTNode {
    std::string value;
public:
    StrNode(string value) ;
    Value evaluate() override ;
};

class IdNode : public ASTNode {
    std::string name;
    SymTable* scope;
public:
    IdNode(std::string n, std::string t, SymTable* s) ;
    Value evaluate() override ;
};

class BinaryNode : public ASTNode {
public:
    ASTNode *left, *right;
    string op;

    BinaryNode(string o, ASTNode* l, ASTNode* r, string t) ;

    Value evaluate() override ;
};

class UnaryNode : public ASTNode {
    public:
        ASTNode *expr;
        string op;
    
        UnaryNode(string o, ASTNode* e, string t) ;
    
        Value evaluate() override ;
    };

class ClassFieldNode : public ASTNode {
    std::string objName; 
    std::string fieldName;
    std::string className;
    // REMOVED: std::vector<SymTable*>& allTables; <--- CAUSE OF BUG
public:
    // Modified constructor: removed 'tables' parameter
    ClassFieldNode(std::string obj, std::string field, std::string clsName, std::string t) 
        : objName(obj), fieldName(field), className(clsName) {
        type = t;
    }

    Value evaluate() override ;
};

class ClassMethodCallNode : public ASTNode {
    std::string objName;
    std::string methodName;
    std::vector<ASTNode*> params;
public:
    ClassMethodCallNode(std::string obj, std::string meth, std::string retType, std::vector<ASTNode*> p) 
        : objName(obj), methodName(meth), params(p) {
        this->type = retType; 
    }

    Value evaluate() override {
        return Value::NEW(this->type, ""); 
    }
};

class AssignmentNode : public ASTNode {
    string id;
    ASTNode* rightSide;
    SymTable* scope;
public:
    AssignmentNode(string name, ASTNode* rs, SymTable* s) : id(name), rightSide(rs), scope(s) {
        type = rs->type; 
    }
    Value evaluate() override ;
};

class PrintNode : public ASTNode {
    ASTNode* expression;
public:
    PrintNode(ASTNode* exp) : expression(exp) { type = exp->type; }
    Value evaluate() override {
        Value val = expression->evaluate();
        std::cout<<val.get_string()<<std::endl;
        return val;
    }
};
class CallNode : public ASTNode {
    string funcName;
    vector<ASTNode*> args;
    SymTable* scope; 
    
public:
    CallNode(string name, vector<ASTNode*> a, SymTable* s) 
        : funcName(name), args(a), scope(s) {}
    
    Value evaluate() override ;
};

class ReturnNode : public ASTNode {
    ASTNode* expression;
public:
    ReturnNode(ASTNode* expr, string t) : expression(expr) { type = t; }
    Value evaluate() override;
};

class ClassAssignmentNode : public ASTNode {
    std::string objName;
    std::string fieldName;
    ASTNode* rightSide;
    SymTable* scope;
public:
    ClassAssignmentNode(std::string obj, std::string field, ASTNode* val, SymTable* s)
        : objName(obj), fieldName(field), rightSide(val), scope(s) {
        type = val->type;
    }

    Value evaluate() override;
};