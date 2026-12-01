#include <stdio.h>
#include <sstream>
#include <fstream>
#include <iostream>
#include <regex>
#include <unordered_map>
#include <vector>

using ifstr = std::ifstream;

std::string read_file(const char* filename)
{
    ifstr ifstrs(filename);
    std::stringstream str;
    str << ifstrs.rdbuf();
    return str.str();
}

void s01(const char* fname)
{
    std::string s = read_file(fname);
    std::regex r("\n");
    std::sregex_token_iterator it(s.begin(), s.end(), r, -1), it_end;

    std::unordered_map<std::string, int> cnt;
    for (; it != it_end; ++it)
        cnt[*it] += 1;
    std::vector<std::pair<int, int>> cnto;
    for (auto& [nm, cnt] : cnt)
        cnto.push_back(std::make_pair(std::stoi(nm), cnt));
    std::sort(cnto.begin(), cnto.end(), [](const auto& lhs, const auto& rhs) { return lhs.second >= rhs.second; });
    int64_t mult = 1;
    for (int i = 0; i < 3; ++i)
        mult *= cnto[i].first;
    printf("p1 %ld\n", mult);
}

void s02(const char* fname)
{
    std::string s = read_file(fname);
    std::regex r("\n");
    std::sregex_token_iterator it(s.begin(), s.end(), r, -1), it_end;

    std::unordered_map<std::string, int> cnt;
    for (; it != it_end; ++it)
        cnt[*it] += 1;
    std::vector<std::pair<int, int>> cnto;
    for (auto& [nm, cnt] : cnt)
        cnto.push_back(std::make_pair(std::stoi(nm), cnt));
    std::sort(cnto.begin(), cnto.end(), [](const auto& lhs, const auto& rhs) { return lhs.second < rhs.second; });
    int64_t mult = 1;
    for (int i = 0; i < 3; ++i)
        mult *= cnto[i].first;
    printf("p2 %ld\n", mult);
}

int main(int argc, const char** argv)
{
    s01(argv[1]);
    s02(argv[1]);
    return 0;
}
