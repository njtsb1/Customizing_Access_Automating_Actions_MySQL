# Project - Customizing Access and Automating Actions in MySQL

## Part 1 – Customizing access with views

In this challenge you will create views on top of the data and implement automated changes using triggers:

- Number of employees per department and location
- List of departments and their managers
- Projects with the largest number of employees (e.g., ordered descending)
- List of projects, departments, and managers
- Which employees have dependents and whether they are managers

In addition, access permissions to the views must be defined according to user account types. Remember that views are stored in the database like a "table", so you can set access permissions on them.

You may create a manager user who will have access to `employee` and `department` information. However, an employee user should not have direct access to department or manager details.

CODE 1:

## Part 2 – Creating triggers for an e‑commerce scenario

### Objective

Triggers are associated with actions that can be taken before or after inserts, updates, or deletes. For this exercise, create triggers for an e‑commerce scenario.

Example base trigger:

CODE 2:

### Deliverables

- Removal triggers: `BEFORE DELETE`
- Update triggers: `BEFORE UPDATE`

**Removal:**  
Users may delete their accounts for various reasons. To avoid losing information about these users, create a `BEFORE DELETE` trigger that archives or preserves user data.

CODE 3:

**Update:**  
Handle insertion of new employees and updates to base salary using `BEFORE INSERT` and `BEFORE UPDATE` triggers respectively.
