%code requires {
  #include <string>
  #include <vector>

  using namespace std;
}

%{
#include <iostream>
#include <fstream>
#include "SymTable.h"
#include "AST.h"
#include "DataInfo.h"
extern FILE* yyin;
extern char* yytext;
extern int yylineno;
extern int yylex();
void yyerror(const char * s);
class SymTable* current;
int errorCount = 0;
vector<string> tempParamTypes;
vector<string> tempParamNames;
vector<SymTable*> tables;
FuncInfo* currentFunc = nullptr;
%}

%union {
     std::string* Str;
     struct ASTNode* Expr;
     std::vector<struct ASTNode*>* InstructionList;
    std::vector<std::string>* StringList;
}

%token BGIN      
%token END        
%token ASSIGN    
%token FUNC     
%token CALL

%token IF      
%token ELSE 
%token WHILE     
%token BREAK     
%token RETURN     
%token ARROW

%token SUPPLY
%token CLASS            
%token MAIN   


%token PLUS
%token MINUS
%token DIVIDE
%token TIMES
%token MOD

%left OR
%left AND
%nonassoc EQ NEQ GT LT GTE LTE
%left PLUS MINUS
%left DIVIDE TIMES MOD 
%right NOT


%token PRINT

%token<Str> ID FLOAT_NR INT_NR TYPE STR TRUE FALSE 
%type <Expr> expr call_func_expr class_call method_class_call statement  return let
%type <Str> func_header  param 
%type <InstructionList> main_body statement_body func_body list_param_without_type main start
%type <StringList> list_param 
%type <Expr> main_types_allowed if_statement while_statement assignment radio_statment else_statement call_func
%start progr 
%%
progr : main { 
            if (errorCount == 0 && $1 != nullptr) {
                cout << "The program is correct! Starting execution..." << endl;
                cout << "--- Executing Main Block ---" << endl;
                for (SymTable* table : tables) {
                    if (!table->classInitInstructions.empty()) {
                        for (ASTNode* node : table->classInitInstructions) {
                            if (node != nullptr) node->evaluate();
                        }
                    }
                }
                for (ASTNode* node : *$1) {
                    if (node != nullptr) node->evaluate();
                }
            }
         }
      | declarations main {
            if (errorCount == 0 && $2 != nullptr) {
                cout << "The program is correct! Starting execution..." << endl;
                cout << "--- Executing Main Block ---" << endl;
                for (SymTable* table : tables) {
                    if (!table->classInitInstructions.empty()) {
                        for (ASTNode* node : table->classInitInstructions) {
                            if (node != nullptr) node->evaluate();
                        }
                    }
                }
                for (ASTNode* node : *$2) {
                    if (node != nullptr) node->evaluate();
                }
            }
         }
      ;

declarations :  decl           
             |  declarations decl    
             ;

decl       : func_def
           | let
           | class_def
           | assignment
           ;



statement_body: { $$ = new vector<ASTNode*>(); }
              | statement_body statement {
                  if($2 != nullptr) $1->push_back($2);
                  $$ = $1;
              }
              ;
main_body: { $$ = new vector<ASTNode*>(); }
         | main_body main_types_allowed {
            if($2 != nullptr) $1->push_back($2);
            $$ = $1;
         }
         ;
main_types_allowed: assignment { $$ = $1; }
                  | radio_statment { $$ = $1; }
                  | call_func  { $$ = $1; }
                  | return { $$ = nullptr; }
                  ;


let  : SUPPLY ID ':' TYPE ';' { 
            auto error = current->addVar($4, $2, Value::NEW(*$4, ""));
            if(!error.empty()){ errorCount++; yyerror(error.c_str()); } 
            $$ = nullptr; 
       }
     | SUPPLY ID ':' TYPE ASSIGN expr ';' { 
            auto error = current->addVar($4, $2, Value::NEW(*$4, ""));
            if(!error.empty()){ yyerror(error.c_str()); errorCount++; }
            
            ASTNode* initAsgn = new AssignmentNode(*$2, $6, current);
            
            if (currentFunc != nullptr) {
                $$ = initAsgn; 
            } else if (current->name.find("Class_") == 0) {
                current->classInitInstructions.push_back(initAsgn);
                $$ = nullptr; 
            } else {
                $$ = initAsgn;
            }
            
       }
     | SUPPLY ID ':' ID ';' { 
            auto exists = current->check_class($4);
            if(!exists.first.empty()){ errorCount++; yyerror(exists.first.c_str()); } 
            auto error = current->addVar($4, $2, Value::NEW(*$4, ""));
            if(!error.empty()){ errorCount++; yyerror(error.c_str()); } 
            $$ = nullptr;
       }
     ;

list_param : param { 
               $$ = new vector<string>(); 
               $$->push_back(*$1);
             }
           | list_param ',' param { 
               $1->push_back(*$3); 
               $$ = $1; 
             }
           ;

param : ID ':' TYPE {
          
            tempParamTypes.push_back(*$3);
            tempParamNames.push_back(*$1);
          
            current->addVar($3, $1, Value::NEW(*$3, ""));
            
            $$ = $3; 
      }
      ;
 
      

main : FUNC MAIN '(' ')' BGIN main_body END   {
            currentFunc = nullptr; 
            $$ = $6;
     }
     ;
     
statement: if_statement     { $$ = $1; }
         | while_statement  { $$ = $1; }
         | assignment       { $$ = $1; }
         | radio_statment   { $$ = $1; }
         | call_func        { $$ = $1; }
         | return           { $$ = $1; }
         | BREAK ';'        { $$ = nullptr; }
         ;

if_statement: IF '(' expr ')' BGIN statement_body END else_statement
          { $$ = nullptr; }
          ;    
          
else_statement: { $$ = nullptr; }
               | ELSE BGIN statement_body END
               { $$ = nullptr; }
               ;
while_statement: WHILE '(' expr ')' BGIN statement_body END
               { $$ = nullptr; }
               ;



radio_statment : PRINT '(' expr ')' ';' { 
                                             $$ = new PrintNode($3);
                                        } 
      ;


list_param_without_type:  { $$ = new std::vector<ASTNode*>(); }
    | expr { 
        $$ = new std::vector<ASTNode*>(); 
        $$->push_back($1); 
    }
    | list_param_without_type ',' expr { 
        $1->push_back($3); 
        $$ = $1; 
    }
    ;




/*        Clase         */
class_body: 
          | class_body let
          | class_body func_def
          ;
class_def: CLASS ID {
                auto error =  current->addClass($2);
                if(!error.empty()) {
                   yyerror(error.c_str());
                   errorCount+=1;
                }
                string scopeName = "Class_" + *$2;
                current = new SymTable(scopeName.c_str(), current);
                tables.push_back(current);
            } ':' BGIN class_body END{
                current = current->getParent();
            };
class_call: ID '.' ID {
     auto data = current->check_class_var($1, $3, tables);
     if (!data.first.empty()) {
          yyerror(data.first.c_str());
           errorCount+=1;
     }
     
     auto objectInfo = current->check_var($1); 
     string className = objectInfo.second.type;
     
     // UPDATED LINE: Removed 'tables' from arguments
     $$ = new ClassFieldNode(*$1, *$3, className, data.second.type);
}
method_class_call: ID'.'ID'('list_param_without_type')'{
     auto data = current-> check_class_func($1,$3,tables);
     if(data.first.empty()==false){
          yyerror(data.first.c_str());
           errorCount+=1;
     }

     auto error = current->call_func($1, tempParamTypes);
     if(!error.empty()){
          yyerror(error.c_str());
           errorCount+=1;
     }
     $$ = new ClassMethodCallNode(*$1, *$3, data.second.returnType, {}); 
     tempParamTypes.clear();
}

/*        Expresii        */

expr : ID {
          auto res = current->check_var($1);
          if (!res.first.empty()) {
               yyerror(res.first.c_str());
                errorCount+=1;
          }
          $$ = new IdNode(*$1, res.second.type, current);
     }
     | INT_NR { $$ = new IntNode{*$1}; }
     | FLOAT_NR {$$ = new FloatNode{*$1}; }
     | STR { $$ = new StrNode{*$1}; }
     | TRUE { $$ = new BoolNode{*$1}; }
     | FALSE { $$ = new BoolNode{*$1};  }
     | class_call { $$ = $1; } 
     | method_class_call { $$ = $1; } 
     | call_func_expr { $$ = $1; } 
     | expr AND expr  {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
          $$ =new BinaryNode("&&",$1,$3,$1->type);
     }     
     | expr OR expr   {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }

          $$ =new BinaryNode("||",$1,$3,$1->type);
     }        
     | NOT expr      {$$ = new IdNode("temp_not", $2->type, current);} 
     | expr EQ expr  {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
          $$ =new BinaryNode("==",$1,$3,$1->type);
     }    
     | expr NEQ expr  {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }

          $$ =new BinaryNode("!=",$1,$3,$1->type);
     }
     | expr LT expr  {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
          $$ =new BinaryNode("<",$1,$3,$1->type);
     }
     | expr LTE expr {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
          $$ =new BinaryNode("<=",$1,$3,$1->type);
     }
     | expr GT expr  {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
          $$ =new BinaryNode(">",$1,$3,$1->type);
     }
     | expr GTE expr  {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
         $$ =new BinaryNode(">=",$1,$3,$1->type);
     }
     | '(' expr ')'   {$$ = $2;}
     | expr PLUS expr  {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
          $$ =new BinaryNode("+",$1,$3,$1->type);
     }
     | expr MINUS expr  {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
          $$ =new BinaryNode("-",$1,$3,$1->type);
     }
     | expr DIVIDE expr  {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
          $$ =new BinaryNode("/",$1,$3,$1->type);
     }
     | expr TIMES expr  {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
          $$ =new BinaryNode("*",$1,$3,$1->type);
     }
     | expr MOD expr    {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
          $$ =new BinaryNode("%",$1,$3,$1->type);
     }
     ;

/*        Functii        */
call_func :  CALL ID '(' list_param_without_type ')' ';' {
     auto data = current->check_fun($2);
     if(!data.first. empty()){
          yyerror(data.first.c_str());
          errorCount+=1;
     }

     std::vector<std::string> types;
     for(auto node : *$4) types.push_back(node->type);

     auto error = current->call_func($2, types);
     if(!error.empty()) { yyerror(error.c_str()); errorCount++; }

     $$ = new CallNode(*$2, *$4, current);
}

call_func_expr : ID '(' list_param_without_type ')' {
     auto data = current->check_fun($1);
     if(!data.first.empty()){
          yyerror(data.first.c_str());
          errorCount++;
     }
     std::vector<std::string> types;
     for(auto node : *$3) types.push_back(node->type);

     auto error = current->call_func($1, types);
     if(!error.empty()){
          yyerror(error.c_str());
          errorCount++;
     }
     ASTNode* node = new CallNode(*$1, *$3, current);
     node->type = data.second.returnType; 
     $$ = node;
}

func_header : FUNC ID {
                auto error =  current->addFunct(new string("pending"), $2,{});
                if(!error.empty()) {
                   yyerror(error.c_str());
                }
                string scopeName = "Function_" + *$2;
                
                current = new SymTable(scopeName.c_str(), current);
                tables.push_back(current);
                currentFunc = &current->getParent()->ids_fun[*$2];
                currentFunc->has_return = false;
                $$ = $2;
            }

func_def   : func_header '(' list_param ')' ARROW TYPE{
                current->getParent()->updateFuncType($1, $6, tempParamTypes, tempParamNames);
               }
               start{
                    current->getParent()->ids_fun[*$1].body = *$8;
                    current = current->getParent();
                    tempParamTypes.clear();
                    tempParamNames.clear();
                    auto error = current->has_return(currentFunc);
                    if(!error.empty()){
                         yyerror(error.c_str());
                         errorCount+=1;
                    }
                    currentFunc = nullptr;

                };
            
           | func_header '(' ')' ARROW TYPE
            { 
                current->getParent()->updateFuncType($1, $5, tempParamTypes, tempParamNames);
            }
            start{
                current->getParent()->ids_fun[*$1].body = *$7;
                
                current = current->getParent();
                tempParamTypes.clear();
                tempParamNames.clear();
                //cout<<currentFunc->name<<endl;
                auto error = current->has_return(currentFunc);
                if(!error.empty()){
                    yyerror(error.c_str());
                    errorCount+=1;
                    }
                currentFunc = nullptr;

            }
           ;

start : BGIN func_body END { $$ = $2; } ;
           ;
func_body : { $$ = new vector<ASTNode*>(); }
          | func_body let { 
                if ($2 != nullptr) $1->push_back($2);
                $$ = $1; 
          }
          | func_body statement {
                if ($2 != nullptr) $1->push_back($2);
                $$ = $1;
          }
          ;
          ;
return    : RETURN expr ';' { 
                              auto val = ASTNode::check_retType(currentFunc,$2);
                              if(!val.empty()){
                              yyerror(val.c_str());
                              errorCount+=1;
                              }
                              //cout<<"functia "<<currentFunc->name<<" are return!"<<endl;
                              currentFunc->has_return = true;
                              $$ = new ReturnNode($2, $2->type);
                         }
                          ;


/*        Asignare        */



assignment : ID ASSIGN expr ';' {
               auto data = current->check_var($1);
               if(!data.first.empty()){
                    yyerror(data.first.c_str());
               }
               if(data.second.type !=$3->type){
                    std::string err = "Error " ;
                    err+=data.second.type;
                    err+=" and ";
                    err+= ($3->type)+" not the same type";
                    yyerror( err.c_str());
                    errorCount+=1;
               }
               $$ = new AssignmentNode(*$1, $3, current);
           }
           | ID '.' ID ASSIGN expr ';' 
           {
               auto data = current->check_class_var($1, $3, tables);
               if (!data.first.empty()) {
                    yyerror(data.first.c_str());
                    errorCount+=1;
               }
               if(data.second.type != $5->type) {
                    string err = "Error: Class field of type " + data.second.type + " assigned with " + $5->type;
                    yyerror(err.c_str());
                    errorCount++;
               }
               $$ = new ClassAssignmentNode(*$1, *$3, $5, current);
           }
           | method_class_call ';'
           ;

%%

void yyerror(const char * s){
     cout << "error:" << s << " at line: " << yylineno << endl;
}

int main(int argc, char** argv){
     yyin=fopen("tesing.cs++","r");
     current = new SymTable("global");
     tables.push_back(current);
     yyparse();
     ofstream out("tables.txt"); 
     for(int i = 0; i < tables.size(); ++i) {
          out << "=== Table: " << tables[i]->name << " ===" << endl;
          tables[i]->printToFile(out); 
          out << endl;
     }
     out.close();
     delete current;
     
}