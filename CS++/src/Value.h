#pragma once 
#include <string>
#include <iostream>
using namespace std;

struct Value
{
    string type;
    int iVal;
    float fVal;
    bool bVal;
    std::string sVal;

    Value(int v) : type("cash"), iVal(v), bVal(v) {}
    Value(float v) : type("elo"), fVal(v), bVal(v) {}
    Value(bool v) : type("flag"), bVal(v) {}
    Value(std::string v) : type("nametag"), sVal(v) {}
    Value() : type("unknown") {}
    static Value NEW(std::string type, std::string value)
    {
        {
            if (value.empty())
            {
                if (type == "cash")
                    return Value(0);
                if (type == "elo")
                    return Value(0.0f);
                if (type == "flag")
                    return Value(false);
                return Value(std::string(""));
            }

            try
            {
                if (type == "cash")
                {
                    return Value(std::stoi(value));
                }
                else if (type == "elo")
                {
                    return Value(std::stof(value));
                }
                else if (type == "flag")
                {
                    return Value(value == "Alive");
                }
                else if (type == "nametag")
                {
                    return Value(value);
                }
            }
            catch (...)
            {
                std::cerr << "Eroare de conversie pentru tipul " << type << " cu valoarea " << value << std::endl;
            }

            return Value();
        }
    }
    std::string get_string() const
    {
        if (type == "cash")
            return to_string(iVal);
        else if (type == "elo")
            return to_string(fVal);
        else if (type == "flag"){
            if (bVal){
                return "ALIVE";
            }
            else{
                return "DEAD";
            }
        }
        else if (type == "nametag")
            return sVal;
        return ""; 
    }
};
