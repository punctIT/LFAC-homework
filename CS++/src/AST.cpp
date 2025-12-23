#include "AST.h"

    void Value::print()
    {   
        if (type == INT) std::cout << iVal;
        else if (type == FLOAT) std::cout << fVal;
        else if (type == BOOL) {
            if(bVal){
                std::cout<<"ALIVE";
            }
            else {
                std::cout<<"DEAD";
            }
        }
        else if (type == STRING) std::cout << sVal;
    }

    std::string ASTNode::check_type(ASTNode *expr1, ASTNode *expr2)
    {
        if(expr1->type !=expr2->type){
               std::string err = "Error " ;
               err+=(expr1->type);
               err+=" and ";
               err+= (expr2->type)+" not the same type";
               return err;
          }
        return "";
    }