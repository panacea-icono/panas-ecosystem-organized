import express from "express";
import { coreInfo } from "./src/index.js";
const app = express();
app.get("/health", (req,res)=>res.json({ ok:true, service:"panas-core", ...coreInfo }));
app.listen(process.env.PORT||4000, ()=>console.log("panas-core up"));
