# Regular Expressions basics:
# Anchors
  # ^ = beginning of line
  # $ = end of line

# word characters
  # \w = [a-zA-Z0-9_]

# non-word characters
  # \W = [^a-zA-Z0-9_]

# digit characters
  # \d = [0-9]

# non-digit characters
  # \D = [^0-9]

# whitespace characters
  # \s = [ \t\r\n]

# non-whitespace characters
  # \S = [^ \t\r\n]

# Quantifiers
  # * = 0 or more
  # + = 1 or more
  # ? = 0 or 1
  # {n} = exactly n
  # {n,} = n or more
  # {n,m} = between n and m
  # | = or
  # () = grouping
  # . = any character except newline
  # \ = escape character
  # [] = character class
  # [^] = negated character class
  # \b = word boundary

Wait-Debugger
# How to select text in a file using regular expressions in PowerShell

Get-Content -Path .\PhoneNumbers.csv -TotalCount 10
(Get-Content .\PhoneNumbers.csv) -match 'smith'
# PowerShell is not case sensitive by default (unless it is...)
# https://www.youtube.com/watch?v=xhJQB6szWFE
# Linux and Mac are case sensitive by default
# This is important for commands like grep, sed, awk, and many tools that have search,
# like vi, more, less, etc.
# We will be discussing PowerShell

# I like Select-String (alias sls) over the match operator because reasons
Get-Help Select-String -Online

# Matches any LastNames starting with the letter 'a'
Get-Content .\PhoneNumbers.csv | Select-String ',a'
Get-Content .\PhoneNumbers.csv | Select-String ',[abc]'    # Matches any LastNames starting with 'a', 'b', or 'c'
Get-Content .\PhoneNumbers.csv | Select-String ',[a-c]'    # Matches any lowercase letter 'a' through 'c'
Compare-Object (Get-Content .\PhoneNumbers.csv | Select-String ',[abc]') (Get-Content .\PhoneNumbers.csv | Select-String ',[a-c]')
Compare-Object (Get-Content .\PhoneNumbers.csv | Select-String ',[abc]') (Get-Content .\PhoneNumbers.csv | Select-String ',[a-c]') -IncludeEqual

Get-Content .\PhoneNumbers.csv | Select-String ',[^a-w]'   # Matches any LastNames not starting with 'a' through 'w'
# Yeah, fun, right? This is why you have to be careful with regex.
Get-Content .\PhoneNumbers.csv | Select-String ',[^a-w\d\(]'   # Matches any LastNames not starting with 'a', 'b', or 'c'

# Let's play with the phone numbers
Get-Content .\PhoneNumbers.csv | Select-String '(555)'
Get-Content .\PhoneNumbers.csv | Select-String '(555)' -SimpleMatch
Get-Content .\PhoneNumbers.csv | Select-String '\(555\)'   # Escape the parentheses

# Fixing the phone number mess
$regex = ',\D?(\d{3})\D?\D?(\d{3})\D?(\d{4})'
(Get-Content .\PhoneNumbers.csv | Select-Object -First 10) -match $regex
(Get-Content .\PhoneNumbers.csv | Select-Object -First 10) | Select-String $regex
(Get-Content .\PhoneNumbers.csv | Select-Object -First 10) -replace $regex, ',($1)$2-$3'

# Matching file names

# Search using regular expressions in PowerShell
Get-ChildItem -Path .\temp | Group-Object Extension
Get-ChildItem .\temp | Where-Object Name -Like '*.log'
Get-ChildItem .\temp | Where-Object Name -Match '\d{4}.log'
Get-ChildItem .\temp | Where-Object Name -Match '-\d{4}.log'

# Search and replace using regular expressions in PowerShell


# Using VS Code and regular expressions search and replace
# https://blog.stevenjudd.com/Advanced-Search-and-Replace-in-VSCode/
# https://code.visualstudio.com/docs/editor/codebasics#_search-and-replace


# Parsing a syslog file using regular expressions in PowerShell


# Steps to learning regular expressions
# 1. Learn the syntax
# 2. Practice, practice, practice
# 3. Use a regex tester
# This was from Copilot chat 😜

# Steven's List
# 1. Stop using the Like operator and start using -Match and -NotMatch
# 2. Use https://regex101.com/ to learn the systax and test your regex
# 3. Use an LLM of your choice to help you build your regex