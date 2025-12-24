#pragma once

#include <string>
#include <vector>
#include "Value.h"
using namespace std;

class ASTNode;

class VarInfo
{
public:
    string type;
    string name;
    Value val;
    VarInfo() {}
    VarInfo(string t, string n, Value v) : type(t), name(n), val(v) {};
};

struct FuncParam
{
    string type;
    string name;
};

class FuncInfo
{
public:
    string returnType;
    string name;
    vector<FuncParam> paramTypes;
    vector<ASTNode*> body;
    Value val;
    bool has_return;
    FuncInfo() {}
    FuncInfo(string *type, string *name, vector<FuncParam> paramTypes) : returnType(*type), name(*name), paramTypes(paramTypes) {}
};
class ClassInfo
{
public:
    string name;
    ClassInfo() {}
    ClassInfo(string *name) : name(*name) {}
};
