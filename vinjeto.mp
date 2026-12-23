%    vinjeto 0.2.2
%    MetaPost ornaments generator
%    Copyright 2026 Sergey Slyusarev
%
%    This program is free software: you can redistribute it and/or modify
%    it under the terms of the GNU General Public License as published by
%    the Free Software Foundation, either version 3 of the License, or
%    (at your option) any later version.
%
%    This program is distributed in the hope that it will be useful,
%    but WITHOUT ANY WARRANTY; without even the implied warranty of
%    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
%    GNU General Public License for more details.
%
%    You should have received a copy of the GNU General Public License
%    along with this program.  If not, see <http://www.gnu.org/licenses/>.

%
% This thing now relies on fiziko
%

if not known fizikoLoaded:
	input fiziko;
else:
	if not fizikoLoaded:
		input fiziko;
	fi;
fi;

%
% Some global variables
%

numeric outlineThickness, meristemResolution, branchSizeResolution;

outlineThickness := 1/3mm;
meristemResolution := 7/4outlineThickness;
branchSizeResolution := 1/2outlineThickness;

numeric sizeSearchStep;
sizeSearchStep := 4;

numeric tileWidth, tileHeight;
tileWidth := 25mm;
tileHeight := 25mm;

%
% Functions of general use
%

vardef pathOutline (expr p, d) =
    interim linecap := rounded;
    save outlinepen, uncycledpath;
    path uncycledpath, rv;
    uncycledpath := subpath (0, length(p)) of p;
    pen outlinepen;
    outlinepen = makepen(for i := 0 step 10 until 350: dir(i) scaled d -- endfor cycle);
    envelope outlinepen of uncycledpath
enddef;

vardef formNumbersString (expr n) =
    "0" for i := 1 upto n: & ", " & decimal(i) endfor
enddef;

vardef shuffleNumbers (expr n) =
	save residualNumbers, updatedResidualNumbers, shuffledNumbers, randomPick, k;
    string residualNumbers, updatedResidualNumbers, shuffledNumbers;
    numeric randomPick, k;
    residualNumbers := formNumbersString(n);
    shuffledNumbers := "";
    for j := n downto 1:
        randomPick := round(uniformdeviate(j));
        k := 0;
        updatedResidualNumbers := "";
        for i = scantokens(residualNumbers):
            k := k + 1;
            if (k <> randomPick):
                if (length(updatedResidualNumbers) > 0):
                    updatedResidualNumbers := updatedResidualNumbers & ", ";
                fi;
                updatedResidualNumbers := updatedResidualNumbers & decimal(i);
            else:
                if (length(shuffledNumbers) > 0):
                    shuffledNumbers := shuffledNumbers & ", ";
                fi;
                shuffledNumbers := shuffledNumbers & decimal(i);
            fi;
        endfor;
        residualNumbers := updatedResidualNumbers;
    endfor;
    residualNumbers & ", " & shuffledNumbers
enddef;

%
% Functions used for ornament generation
%

vardef makeLeafSide (expr p, sideSign, n, l) = 
	save newPath, nextVector, t;
	path newPath;
	pair nextVector;
	numeric t[];
	nextVector := point 0 of p;
	newPath := nextVector;
	t1 := 0;
	for i := l/5 step l/5 until l:
		t2 := arctime i of p;
		nextVector := nextVector + ((point t2 of p) - (point t1 of p)) rotated (sideSign*20*n*((i/l)**(2/3)));
		newPath := newPath -- nextVector;
		t1 := t2;
	endfor;
	point 0 of newPath for i := 1 upto length(newPath): .. (point i of newPath) endfor
enddef;

vardef makeBranchPath@#(expr brOrigin, brAngle, brBudTime, scaleNumber, brFlipped, makeWholePic) =
	save brPath, p, branchFailed;
	path brPath, p[];
	boolean branchFailed;
	branchFailed := false;
	if makeWholePic:
		save brPic;
		picture brPic;
	fi;
	if (str @# = "leafA") or (str @# = "leafB"):
		save brScale, t, c, sideSign;
		numeric brScale, t[], c[], sideSign;
		brScale := brMaxSize@# - scaleNumber*brsResolution;
		if brFlipped:
			sideSign := -1;
			p1 := subpath (brBudTime, length(meristemPath[currentMeristemNumber])) of meristemPath[currentMeristemNumber];			
		else:
			sideSign := 1;
			p1 := subpath (brBudTime, 0) of meristemPath[currentMeristemNumber];		
		fi;
		t0 := length(p1);
		t1 := arctime brScale of p1;
		if (t1 < t0):
			p5 := subpath (0, t1) of p1;
			if str @# = "leafA":
				p2 := makeLeafSide(p5, sideSign, 8/3, brScale);
			else:
				p2 := makeLeafSide(p5, sideSign, 9/4, brScale);
			fi;
			if (countIntersections(p2, branchOutline[meristemParentBranch[currentMeristemNumber]], 2, false)) = 1:
				if str @# = "leafA":
					p3 := makeLeafSide(p5, sideSign, 2/3, brScale);
				else:
					p3 := makeLeafSide(p5, sideSign, 1/2, brScale);
				fi;
				p4 := subpath (0, (arctime 2/5brScale of p3)) of p3;
				brPath := reverse(p2{((direction 0 of reverse (p2)) rotated (180-120*sideSign))}..reverse(p4)--cycle);
				if (countIntersections(brPath, branchOutline[meristemParentBranch[currentMeristemNumber]], 3, false)) <> 2:
					branchFailed := true;
				fi;
			else:
				branchFailed := true;
			fi;
		else:
			branchFailed := true;
		fi;
		if (makeWholePic):
			brPic := image(
				draw brPath;
				if length(brPath) > 0:
					draw p2;
					draw p3;
				fi;
			);
			p5 := subpath (0, length(brPath) - length(p2)) of brPath;
			t2 := xpart(p5 intersectiontimes branchOutline[meristemParentBranch[currentMeristemNumber]]);
			if t2 > 0:
				p5 := subpath (0, t2) of p5;
			fi;
			meristemSuppressionLength := ceiling(4/3arclength(p5)/mrResolution);
		fi;
		if not branchFailed:
			if checkSymIntersections(brPath):
				branchFailed := true;
			fi;
		fi;
	elseif (str @# = "curlA") or (str @# = "curlB"):
		brPath := applyBranchTransform(brTemplateSizes@#[scaleNumber], brTemplateFlippedSizes@#[scaleNumber], brOrigin, brAngle, brFlipped);
		if xpart((subpath (1/10, length(brPath)) of brPath) intersectiontimes branchPath[meristemParentBranch[currentMeristemNumber]]) > 0:
			branchFailed := true;
		elseif xpart((subpath ((arctime 7olThickness of brPath), length(brPath)) of brPath) intersectiontimes branchOutline[meristemParentBranch[currentMeristemNumber]]) > 0:
			branchFailed := true;
		fi;
		if (makeWholePic):
			brPic := image(
				draw brPath;
			);
			p0 := subpath (0, (arctime 7olThickness of brPath)) of brPath;
			p0 := subpath (0, xpart(p0 intersectiontimes branchOutline[meristemParentBranch[currentMeristemNumber]])) of p0;
			meristemSuppressionLength := ceiling(2arclength(p0)/mrResolution);
		fi;
		if (not branchFailed) and (symmetryMode > 0):
			if xpart(brOrigin) = 0:
				if checkSymIntersections(subpath (1/10, length(brPath)) of brPath):
					branchFailed := true;
				fi;
			else:
				if checkSymIntersections(brPath):
					branchFailed := true;
				fi;
			fi;
		fi;
	elseif str @# = "berryA":
		brPath := applyBranchTransform(brTemplateSizes@#[scaleNumber], brTemplateFlippedSizes@#[scaleNumber], brOrigin, brAngle, brFlipped);
		if xpart((subpath(2, 6) of brPath) intersectiontimes branchOutline[meristemParentBranch[currentMeristemNumber]]) > 0:
			branchFailed := true;
		elseif xpart(brPath intersectiontimes branchPath[meristemParentBranch[currentMeristemNumber]]) > 0:
			branchFailed := true;
		fi;
		if (makeWholePic):
			brPic := image(
				draw brPath;
			);
			meristemSuppressionLength := 3;
		fi;	
		if not branchFailed:
			if checkSymIntersections(brPath):
				branchFailed := true;
			fi;
		fi;
	fi;
	if branchFailed:
		brPath := (0, 0);
	fi;
	if (makeWholePic):
		brPic
	else:
		brPath
	fi
enddef;

vardef applyBranchTransform (expr branchPath, branchPathFlipped, brOrigin, brAngle, brFlipped) =
    ((if brFlipped: branchPathFlipped else: branchPath fi) rotated brAngle) shifted brOrigin
enddef;

vardef checkSymIntersections (expr p) =
	save rv;
	boolean rv;
	rv := false;
	if symmetryMode > 0:
		if symmetryMode = 1:
			if xpart(p intersectiontimes (p rotated 180)) > 0:
				rv := true;
			fi;
		elseif symmetryMode = 2:
			if xpart(urcorner(p)) > -1/4olThickness: % since every imprecision exactly doubles here, the threshold is smaller 
				rv := true;
			fi;
		fi;
	fi;
	rv
enddef;

vardef addBranch@#(expr brPath, brActive, brOrigin, brAngle, brScale, brFlipped, isNegative) =
    save brPathToStore, brNumber;
    path brPathToStore;
    numeric brNumber;
    if isNegative:
		brNumber := -branchNumber;
	else:
		branchNumber := branchNumber + 1;
		brNumber := branchNumber;
	fi;
    if (path brPath):
		brPathToStore := brPath;
	else:
		brPathToStore := pathpart brPath;
    fi;
    if (length(str @#) > 0):
        branchType[brNumber] := str @#;
    else:
        branchType[brNumber] := "generic";
    fi;
    branchPath[brNumber] := brPathToStore;
    if (picture brPath):
		branchElements[brNumber] := brPath;
    fi;
    branchOutline[brNumber] := pathOutline(brPathToStore, olThickness);
    branchOutlineAndBranchItself[brNumber] := pathOutline(brPathToStore, olThickness) -- brPathToStore;
    branchOutlineLLx[brNumber] := xpart(llcorner(branchOutline[brNumber]));
    branchOutlineLLy[brNumber] := ypart(llcorner(branchOutline[brNumber]));
    branchOutlineURx[brNumber] := xpart(urcorner(branchOutline[brNumber]));
    branchOutlineURy[brNumber] := ypart(urcorner(branchOutline[brNumber]));
    branchActive[brNumber] := brActive;
    branchOrigin[brNumber] := brOrigin;
    branchAngle[brNumber] := brAngle;
    branchScale[brNumber] := brScale;
    branchLength[brNumber] := arclength(brPathToStore);
    if (branchLength[brNumber] = 0): branchLength[brNumber] := 1; fi;
    branchFlipped[brNumber] := brFlipped;
    if known currentMeristemNumber:
		branchParent[brNumber] := meristemParentBranch[currentMeristemNumber];
	else:
		branchParent[brNumber] := -1;
    fi;
    if known brMaxLocation:
		branchLocation[brNumber] := brMaxLocation;
	else:
		branchLocation[brNumber] := -1;
    fi;
    if known currentMeristemNumber:
		branchParentMeristem[brNumber] := meristemSegment[currentMeristemNumber];
	else:
		branchParentMeristem[brNumber] := -1;
    fi;
enddef;


vardef addMeristem@#(expr mrPath, mrOrientation, mrSegment, mrParentBranch, mrResized) =
    meristemNumber := meristemNumber + 1;
    meristemPath[meristemNumber] := mrPath;
    meristemOrientation[meristemNumber] := mrOrientation;
    meristemSegment[meristemNumber] := mrSegment;
    meristemParentBranch[meristemNumber] := mrParentBranch;
    meristemResized[meristemNumber] := mrResized;
    meristemOrder[meristemNumber] := shuffleNumbers(floor(arclength(meristemPath[meristemNumber])/mrResolution));
    if (length(str @#) > 0):
        meristemType[meristemNumber] := str @#;
    else:
        meristemType[meristemNumber] := "generic";
    fi;
enddef;

vardef addBranchMeristem@# =
    save mrOrientation, mrSegment, mrPath;
    path mrPath;
    numeric mrOrientation;
    for i := 0 upto branchMeristemCount.scantokens(branchType[branchNumber]) - 1:
        mrOrientation := branchMeristemOrientation.scantokens(branchType[branchNumber])[i];
        mrSegment := branchMeristemSegment.scantokens(branchType[branchNumber])[i];
        if branchFlipped[branchNumber]:
            mrOrientation := -mrOrientation;
            mrPath := brMeristemFlippedSizes.scantokens(branchType[branchNumber])[i][branchScale[branchNumber]]
        else:
            mrPath := brMeristemSizes.scantokens(branchType[branchNumber])[i][branchScale[branchNumber]]
        fi;
        addMeristem.scantokens(branchType[branchNumber])(
            (mrPath rotated branchAngle[branchNumber]) shifted branchOrigin[branchNumber],
            mrOrientation,
            mrSegment,
            branchNumber,
            true);
    endfor;
enddef;

vardef addSymBranches =
    if symmetryMode = 1:
        addBranch.scantokens(branchType[branchNumber])(
            branchElements[branchNumber] rotated 180,
            branchActive[branchNumber],
            branchOrigin[branchNumber] rotated 180,
            branchAngle[branchNumber] + 180,
            branchScale[branchNumber],
            branchFlipped[branchNumber],
            false);
	elseif symmetryMode = 2:
		addBranch.scantokens(branchType[branchNumber])(
			branchElements[branchNumber] xscaled -1,
			branchActive[branchNumber],
			branchOrigin[branchNumber] xscaled -1,
			180 - branchAngle[branchNumber],
			branchScale[branchNumber],
			not branchFlipped[branchNumber],
            true);
    elseif symmetryMode = 3:
        for i := -1 upto 1:
            for j := -1 upto 1:
                if (i <> 0) or (j <> 0):
                    addBranch.scantokens(branchType[branchNumber])(
                        branchElements[branchNumber] shifted (i*tileWidth, j*tileHeight),
                        false,
                        branchOrigin[branchNumber] shifted (i*tileWidth, j*tileHeight),
                        branchAngle[branchNumber],
                        branchScale[branchNumber],
                        branchFlipped[branchNumber],
                        false);
                fi;
            endfor;
        endfor;
    elseif symmetryMode = 4:
        addBranch.scantokens(branchType[branchNumber])(
            branchElements[branchNumber] xscaled -1,
            branchActive[branchNumber],
            branchOrigin[branchNumber] xscaled -1,
            180 - branchAngle[branchNumber],
            branchScale[branchNumber],
            not branchFlipped[branchNumber],
            false);
        addBranch.scantokens(branchType[branchNumber-1])(
            branchElements[branchNumber] rotated 180,
            branchActive[branchNumber-1],
            branchOrigin[branchNumber-1] rotated 180,
            branchAngle[branchNumber-1] + 180,
            branchScale[branchNumber-1],
            branchFlipped[branchNumber-1],
            false);
        addBranch.scantokens(branchType[branchNumber-2])(
            branchElements[branchNumber] yscaled -1,
            branchActive[branchNumber-2],
            branchOrigin[branchNumber-2] yscaled -1,
            -branchAngle[branchNumber-2],
            branchScale[branchNumber-2],
            not branchFlipped[branchNumber-2],
            false);
        fi;
enddef;

vardef addBud@#(expr mrLocTime, s, wA, wB) =
    save l;
    if not known meristemBuds@#[currentMeristemNumber]:
		if meristemResized[currentMeristemNumber]:
			meristemBuds.@#[currentMeristemNumber] := (1, 0) for i := 1 upto length(meristemPath[currentMeristemNumber]): -- (1, 0) endfor;
		else:
			meristemBuds.@#[currentMeristemNumber] := (1, 0) for i := 1 upto floor(arclength(meristemPath[currentMeristemNumber])/(mrResolution)): -- (1, 0) endfor;
		fi;
    fi;
    l := length(meristemBuds.@#[currentMeristemNumber]);
    if l > wA + wB + 1:
        if mrLocTime <= wA:
            meristemBuds.@#[currentMeristemNumber] :=
                for i := 0 upto wA + wB: (s, 0) -- endfor
                (subpath (wA + wB + 1, l) of meristemBuds.@#[currentMeristemNumber]);
        elseif mrLocTime >= l - wB:
            meristemBuds.@#[currentMeristemNumber] :=
                (subpath (0, l - (wA + wB) - 1) of meristemBuds.@#[currentMeristemNumber])
                for i := 0 upto wA + wB: -- (s, 0) endfor;
        else:
            meristemBuds.@#[currentMeristemNumber] :=
                (subpath (0, mrLocTime - wA - 1) of meristemBuds.@#[currentMeristemNumber])
                for i := 0 upto wA + wB: -- (s, 0) endfor
                -- (subpath (mrLocTime + wB + 1, l) of meristemBuds.@#[currentMeristemNumber]);
        fi;
    else:
        meristemBuds.@#[currentMeristemNumber] := (s, 0) for i := 1 upto l: -- (s, 0) endfor;
    fi;
enddef;

vardef checkBud@#(expr mrLocTime) =
	if not known meristemBuds.@#[currentMeristemNumber]:
		1
	else:
		xpart(point mrLocTime of meristemBuds.@#[currentMeristemNumber])
	fi
enddef;

vardef checkIfBudsLeft@# =
    if not known meristemBuds.@#[currentMeristemNumber]:
        true
    else:
        xpart(ulcorner(meristemBuds.@#[currentMeristemNumber])) <= branchNSizes@#
    fi
enddef;

vardef sortBuds@#(expr budsList) =
	save pivot, preList, postList, nPre, nPost, isSorted, budValue, lastValue, rv;
    numeric pivot, budValue, lastValue, nPre, nPost;
    string preList, postList, rv;
    boolean isSorted;
    isSorted := true;
    preList := "";
    postList := "";
    nPre := 0;
    nPost := 0;
    lastValue := -infinity;
    for i = scantokens(budsList):
        budValue := checkBud@#(i);
        if (unknown pivot):
            pivot := budValue;
        fi;
        if (budValue > pivot):
            if (length(postList) > 0):
                postList :=  ", " & postList;
            fi;
            postList := decimal(i) & postList;
            nPost := nPost + 1;
        elseif (budValue < pivot):
            if (length(preList) > 0):
                preList := ", " & preList;
            fi;
            preList := decimal(i) & preList;
            nPre := nPre + 1;
        else:
            if (length(preList) > 0):
                preList := preList & ", ";
            fi;
            preList := preList & decimal(i);
            nPre := nPre + 1;
        fi;
        if (budValue < lastValue):
            isSorted := false;
        fi;
        lastValue := budValue;
    endfor;
    if isSorted:
        rv := budsList;
    else:
        if ((nPre > 0) and (nPost > 0)):
            rv := sortBuds@#(preList) & ", " & sortBuds@#(postList);
        else:
            rv := sortBuds@#(preList & postList);
        fi;
    fi;
    rv
enddef;

vardef positionBranch@#(expr mrNumber) =
    save budTime, brAngle, brOrigin, brSizeUpperLimit, brMaxOrigin, brMaxBudTime, brMaxAngle, brMaxScale, brMaxScaleLoc, brFlipped, directionVector, currentMeristemNumber, budTime, currentBranchLocation, brMaxLocation;
    path brCandidatePath;
    numeric budTime, brAngle, brScale, brMaxBudTime, brMaxAngle, brMaxScale, brMaxScaleLoc, currentMeristemNumber, budTime, currentBranchLocation, brMaxLocation;
    currentMeristemNumber := mrNumber;
    pair brOrigin, directionVector, brMaxOrigin;
    boolean brFlipped;
    if meristemOrientation[currentMeristemNumber] = 1:
        brFlipped := true;
    else:
        brFlipped := false;
    fi;
    brMaxScale := infinity;
    brMaxScaleLoc := 0;
    if checkIfBudsLeft@#:
        for rawBudTime = scantokens(sortBuds@#(meristemOrder[currentMeristemNumber])):
            brSizeUpperLimit := checkBud@#(rawBudTime);
            exitif (brSizeUpperLimit > branchNSizes@#) or (brSizeUpperLimit >= brMaxScale);
            if (meristemResized[currentMeristemNumber]):
				budTime := rawBudTime;
			else:
				budTime := arctime (mrResolution * rawBudTime) of meristemPath[currentMeristemNumber]; 
			fi;
			brOrigin := point budTime of meristemPath[currentMeristemNumber];
			if (length(meristemPath[currentMeristemNumber]) > 0):
				directionVector := direction budTime of meristemPath[currentMeristemNumber];
				if abs(directionVector) > 0:
					brAngle := 90 + angle(directionVector);
				else:
					brAngle := 90 + angle((point (budTime + 1/10) of meristemPath[currentMeristemNumber]) - (point (budTime - 1/10) of meristemPath[currentMeristemNumber]));
				fi;
			else:
				if (xpart(brOrigin) = 0) and (symmetryMode = 2):
					forever:
						brAngle := -uniformdeviate(45);
						exitif length(makeBranchPath@#(brOrigin, brAngle, 0, 1, brFlipped, false)) > 0;
					endfor;
				else:
					brAngle := uniformdeviate(360);
				fi;
			fi;
			currentBranchLocation := arclength (subpath 
				(0, xpart(branchPath[meristemParentBranch[currentMeristemNumber]] intersectiontimes ((dir(brAngle+90)*1mm -- dir(brAngle-90)*1mm) shifted brOrigin)))
				of branchPath[meristemParentBranch[currentMeristemNumber]]);
			brScale := findRightSize@#(
				brFlipped,
				brOrigin,
				brAngle,
				budTime,
				brSizeUpperLimit);
			addBud@#(rawBudTime, brScale, 0, 0);
			if (brScale < brMaxScale):
				brMaxScale := brScale;
				brMaxScaleLocTime := rawBudTime;
				if (brScale <= branchNSizes@#):
					brMaxOrigin := brOrigin;
					brMaxAngle := brAngle;
					brMaxBudTime := budTime;
					brMaxLocation := currentBranchLocation;
				fi;
			fi;
        endfor;
        meristemOrder[currentMeristemNumber] := sortBuds@#(meristemOrder[currentMeristemNumber]);
        if (brMaxScale <= branchNSizes@#):
        	save meristemSuppressionLength;
			meristemSuppressionLength := 0;
			addBranch@#(makeBranchPath@#(brMaxOrigin, brMaxAngle, brMaxBudTime, brMaxScale, brFlipped, true), true, brMaxOrigin, brMaxAngle, brMaxScale, brFlipped, false);
            forsuffixes bt := scantokens(liveBranchTypesList): % suppress meristem for all types of branches
				if brFlipped:
					addBud.bt(brMaxScaleLocTime, infinity, 1, meristemSuppressionLength);
				else:
					addBud.bt(brMaxScaleLocTime, infinity, meristemSuppressionLength, 1);
				fi;
            endfor;
            %if branchActualMaxSize@# < brMaxSize@# - brMaxScale*brsResolution:
			%	branchActualMaxSize@# := brMaxSize@# - brMaxScale*brsResolution;
            %fi;
            %if branchActualMinSize@# > brMaxSize@# - brMaxScale*brsResolution:
			%	branchActualMinSize@# := brMaxSize@# - brMaxScale*brsResolution;
            %fi;
            addBranchMeristem@#;
            addSymBranches;
        fi;
    fi;
enddef;

vardef findRightSize@#(expr brFlipped, brOrigin, brAngle, brBudTime, maxSize) =
    save rv, intersects, usedStep;
    numeric usedStep;
    boolean intersects;
    if (branchNSizes@# - maxSize) > sizeSearchStep:
		usedStep := sizeSearchStep;
    else:
		usedStep := 1;
    fi;
	rv := infinity;
    for i := maxSize step usedStep until branchNSizes@#:
		intersects := checkIfIntersects(makeBranchPath@#(brOrigin, brAngle, brBudTime, i, brFlipped, false), brFlipped);
		if (not intersects): rv := i; fi;		
		exitif (not intersects);
    endfor;
    if (rv > maxSize) and (usedStep > 1):
		for i := min(max(maxSize, (rv - sizeSearchStep + 1)), branchNSizes@#) upto min(rv - 1, branchNSizes@#):
			intersects := checkIfIntersects(makeBranchPath@#(brOrigin, brAngle, brBudTime, i, brFlipped, false), brFlipped);
			if (not intersects): rv := i; fi;	
			exitif (not intersects);
		endfor;
    fi;
	rv
enddef;

vardef checkIfIntersects(expr brPath, brFlipped) =
    save intersects;
    boolean intersects;
    if (length(brPath) = 0):
		intersects := true;
	else:
		save bbCorners;
		pair bbCorners[];
		intersects := false; % self-intersections are checked in makebranchpath
		bbCorners0 := llcorner(brPath);
		bbCorners1 := urcorner(brPath);
		if (ypart(bbCorners1) > seedPictureURy):
			intersects := true;
		elseif (ypart(bbCorners0) < seedPictureLLy):
			intersects := true;
		elseif (xpart(bbCorners1) > seedPictureURx):
			intersects := true;
		elseif (xpart(bbCorners0) < seedPictureLLx):
			intersects := true;
		fi;
		if not intersects:
			for i := 0 upto branchNumber:
				if (i <> meristemParentBranch[currentMeristemNumber]): % it's faster when nested
					if 	(not ((xpart(bbCorners1) < branchOutlineLLx[i]))):
						if (not ((xpart(bbCorners0) > branchOutlineURx[i]))):
							if (not ((ypart(bbCorners1) < branchOutlineLLy[i]))):
								if (not ((ypart(bbCorners0) > branchOutlineURy[i]))):
									if not ((branchParent[i] = meristemParentBranch[currentMeristemNumber]) 
										and (branchFlipped[i] <> brFlipped)
										and (branchParentMeristem[i] = meristemSegment[currentMeristemNumber])
										and (
												abs(currentBranchLocation - branchLocation[i]) 
												< 1/3branchLength[meristemParentBranch[currentMeristemNumber]]
												)
											):
										if (xpart(brPath intersectiontimes branchOutlineAndBranchItself[i]) >= 0): % there was also a check for intersection brPath[i] before
											intersects := true;
										fi;
									fi;
								fi;
							fi;
						fi;
					fi;
				fi;
				exitif intersects;
			endfor;
		fi;
	fi;
    intersects
enddef;

% Every type of branches is described here

path branchTemplate.curlA;
numeric branchMeristemStart.curlA[], branchMeristemStop.curlA[], branchMeristemOrientation.curlA[], branchMeristemSegment.curlA[], branchMeristemCount.curlA, branchMaxSize.curlA;
branchTemplate.curlA := ((1/2,0) for a := 60 step 30 until 360: .. (cosd(a), sind(a)) scaled 1/2(1-a/360) endfor) shifted (-1/2, 0);
branchMeristemStart.curlA0 := 1/4;
branchMeristemStop.curlA0 := 2;
branchMeristemOrientation.curlA0 := 1;
branchMeristemSegment.curlA0 := 1;
branchMeristemStart.curlA1 := 1/4;
branchMeristemStop.curlA1 := 6;
branchMeristemOrientation.curlA1 := -1;
branchMeristemSegment.curlA1 := 1;
branchMeristemCount.curlA := 2;
branchMinSize.curlA := 3mm;
branchMaxSize.curlA := 2cm;
branchTurns.curlA := 1;

path branchTemplate.curlB;
numeric branchMeristemStart.curlB[], branchMeristemStop.curlB[], branchMeristemOrientation.curlB[],branchMeristemSegment.curlB[], branchMeristemCount.curlB, branchMaxSize.curlB;
branchTemplate.curlB := ((1/2,0) for a := 60 step 30 until 600: .. (cosd(a), sind(a)) scaled 1/2(1-a/540) endfor) shifted (-1/2, 0);
branchMeristemStart.curlB0 := 1/4;
branchMeristemStop.curlB0 := 8;
branchMeristemOrientation.curlB0 := 1;
branchMeristemSegment.curlB0 := 1;
branchMeristemStart.curlB1 := 1/4;
branchMeristemStop.curlB1 := 10;
branchMeristemOrientation.curlB1 := -1;
branchMeristemSegment.curlB1 := 1;
branchMeristemCount.curlB := 2;
branchMinSize.curlB := 3mm;
branchMaxSize.curlB := 2cm;
branchTurns.curlB := 2;

path branchTemplate.leafA;
numeric branchMeristemCount.leafA, branchMinSize.leafA, branchMaxSize.leafA;
branchMeristemCount.leafA := 0;
branchMinSize.leafA := 11/4mm;
branchMaxSize.leafA := 6mm;

path branchTemplate.leafB;
numeric branchMeristemCount.leafB, branchMinSize.leafB, branchMaxSize.leafB;
branchMeristemCount.leafB := 0;
branchMinSize.leafB := 11/4mm;
branchMaxSize.leafB := 6mm;

path branchTemplate.berryA;
numeric branchMeristemCount.berryA, branchMinSize.berryA, branchMaxSize.berryA;
branchTemplate.berryA := fullcircle shifted(-1/2, 0) shifted (-3/10, 4/10);
branchMeristemCount.berryA := 0;
branchMinSize.berryA := 1mm;
branchMaxSize.berryA := branchMinSize.berryA + 3branchSizeResolution;

vardef branchPic(expr brNumber) =
    save brType, p, q, t, a, w;
    pair pp[];
    path p[], q[];
    numeric t, a[], w[];
    string brType;
	brType := branchType[brNumber];
    image(
        if (brType = "curlA") or (brType = "curlB"):
            p0 := branchPath[brNumber];
            draw p0 withpen normalpen;
        elseif (brType = "leafA") or (brType = "leafB"):
            p0 := branchPath[brNumber];
            draw p0 withpen thinpen;
			j := 0;
			for i within (branchElements[brNumber]):
				j := j + 1;
				p[j] := pathpart i;
			endfor;
			a1 := angle(direction 0 of p2);
			j := 0;
			a1 := 0;
			save leafInitialAngle, shadingPic;
			leafInitialAngle := 30;
			picture shadingPic;
 			shadingPic := image( % it's a mess, clean up later
				if transverseLeafShading:
					for i := 0 step (shadingDensity/3)/sind(leafInitialAngle) until arclength(p2):
						j := j + 1;
						t1 := arctime i of p2;
						a0 := angle(direction t1 of p2);
						a1 := a0;% a1 * ((j-1)/j) + a0*(1/j);
						if (branchFlipped[brNumber]):
							a2 := a1 + 70;
							a3 := a1 + leafInitialAngle;
						else:
							a2 := a1 - 70;
							a3 := a1 - leafInitialAngle;
						fi;
						pp1 := point t1 of p2;
						pp2 := pp1 shifted (dir(a2)*1/100pt);
						pp3 := pp1 shifted (dir(a2)*(arclength(p2)/3));
						q1 := pp2 {dir(a3)} .. pp3;
						pp0 := q1 intersectiontimes p1;
						a5 := angle(direction xpart(pp0) of q1);
						q1 := subpath (0, xpart(pp0)) of q1;
						q1 := ((point 0 of q1) shifted (dir(a3 + 180)*shadingDensity)) .. q1;
						if (i > 0):
							a4 := angle(direction ypart(pp0) of p1) + 180;
							w1 := abs((point 0 of q1) - (point 0 of q2))*abs(sind(a0-a3))/shadingDensity;
							w2 := abs((point length(q1) of q1) - (point length(q2) of q2))*abs(sind(a4-a5))/shadingDensity;
							draw brush(q1)(orderFade(offsetPathLength[w1,w2], j)*minStrokeWidth);
						fi;
						q2 := q1;
					endfor;
				else:
					save leafLine, leafTemplate;
					path leafLine[], leafTemplate;
					leafLine0 := point 0 of p2 for j := 1 upto 2: .. (point j of p2) endfor .. {dir(angle(direction 0 of reverse(p2)) + 180)}point 0 of reverse(p2);
					leafLine1 := point 0 of p2 for j := 1 upto 2: .. (point j of p3) endfor .. {dir(angle(direction 0 of reverse(p2)) + 180 if (branchFlipped[brNumber]): -60 else: +60 fi)}point 0 of reverse(p2);
					leafLine0 := pathSubdivide(leafLine0, 2);
					leafLine1 := pathSubdivide(leafLine1, 2);
					leafTemplate := offsetPathTemplate(leafLine0, 0)(abs((point offsetPathTime of leafLine0) - (point offsetPathTime of leafLine1))/shadingDensity);
					for i := 1 upto 3:
						leafLine2 := point 0 of leafLine0 for j := 1 upto length(leafLine0): .. (i/4)[point j of leafLine0, point j of leafLine1] endfor .. point length(leafLine0) of leafLine0;
						draw brush(leafLine2)((3/2-offsetPathLength)*minStrokeWidth*orderFade(2/5ypart(point offsetPathTime of leafTemplate), i));
					endfor;
				fi;
			);
			clip shadingPic to p0;
			draw shadingPic;
		elseif brType = "berryA":
			p0 := branchPath[brNumber];
			pp1 := point 0 of  p0;
			pp2 := 1/2[pp1, point 4 of p0];
			pp3 := point 1 of  p0;
			pp4 := 1/2[point 5 of p0, pp2];
			w1 := (brMaxSize.berryA - branchScale[brNumber]*brsResolution);
			a1 := branchAngle[brNumber] + 90;
			if branchFlipped[brNumber]:
				a1 := a1 + 180;
			fi;
			draw branchOrigin[brNumber] {dir(a1)} .. pp3 withpen thinpen;
			draw sphere.cs(w1) shifted pp2;
			fill (fullcircle scaled (1pt*ornamentScaleFactor)) shifted pp4;
        else:
            if(length(branchPath[brNumber]) > 0):
                draw branchPath[brNumber] withpen normalpen;
            fi;
        fi;
    )
enddef;

%
% Fills stand for fills, paths stand for branches.
% Colors determine properties.
% red = 1, means "branch is visible"
% green = 1, means "branch has meristem"
%

def pictureToBranches (expr seedPicture) =
begingroup
save pathToMakeBranch, numberOfParts, minSize, t;
    path pathToMakeBranch[];
    numeric numberOfParts, minSize, t;
    minSize := 10mrResolution;
    for particularPath within seedPicture:
        if not filled particularPath:
            pathToMakeBranch0 := pathpart particularPath;
            if greenpart(colorpart particularPath) = 1:
				numberOfParts := ceiling(arclength(pathToMakeBranch0) / minSize);
			else:
				numberOfParts := 1;
			fi;
            if (numberOfParts = 0):
                numberOfParts := 1;
            fi;
            pathToMakeBranch2 := pathToMakeBranch0;
            for i := 1 upto numberOfParts:
				t := (arctime (arclength(pathToMakeBranch0)/numberOfParts) of pathToMakeBranch2); 
                pathToMakeBranch1 := subpath (0, t) of pathToMakeBranch2; % if done in one step, it causes arithmetic overflow with very long paths
                pathToMakeBranch1 := simplifyPath(pathToMakeBranch1);
                pathToMakeBranch2 := subpath (t, length(pathToMakeBranch2)) of pathToMakeBranch2;
                addBranch.generic(pathToMakeBranch1, redpart(colorpart particularPath) = 1, (0, 0), 0, 1, false, false);
                if (greenpart(colorpart particularPath) = 1):
                    addMeristem (pathToMakeBranch1, 1, 1, branchNumber, false);
                fi;
            endfor;
        fi;
    endfor;
endgroup
enddef;

string branchTypesList;
branchTypesList := "generic, curlA, curlB, leafA, leafB, berryA";

string liveBranchTypesList;
liveBranchTypesList := "curlA, curlB, leafA, leafB, berryA";

string templatedBranchTypesList;
templatedBranchTypesList := "curlA, curlB, berryA";

numeric k;
begingroup;
save p, t;
path p[];
numeric t[];
forsuffixes i := scantokens(liveBranchTypesList):
	if known branchTemplate.i:
		path branchTemplateFlipped.i;
		branchTemplateFlipped.i := branchTemplate.i yscaled -1;
		path branchTemplateSizes.i[], branchTemplateFlippedSizes.i[], branchMeristemFlippedSizes.i[][], branchMeristemSizes.i[][];
	fi;
	numeric branchNSizes.i;
	k := 0;
	for j := branchMaxSize.i step -branchSizeResolution until branchMinSize.i:
		k := k + 1;
		if known branchTemplate.i:
			branchTemplateSizes.i[k] := branchTemplate.i scaled (j-branchSizeResolution);
			if (str i = "curlA") or (str i = "curlB"):
				p1 := ((fullcircle shifted (-1/2, 0)) scaled 2/3pt) rotated (angle(direction 0 of reverse(branchTemplateSizes.i[k])) + 90);
				branchTemplateSizes.i[k] := branchTemplateSizes.i[k] -- p1 shifted (point 0 of reverse(branchTemplateSizes.i[k]));
			fi;
			branchTemplateFlippedSizes.i[k] := branchTemplateSizes.i[k] yscaled -1;
			for l := 0 upto branchMeristemCount.i - 1:
				branchMeristemSizes.i[l][k] := subpath (branchMeristemStart.i[l], length(branchTemplateSizes.i[k]) - 8 - branchMeristemStop.i[l]) of branchTemplateSizes.i[k];
				branchMeristemSizes.i[l][k] := 
					(point 0 of branchMeristemSizes.i[l][k]) 
						for m := meristemResolution step meristemResolution until arclength(branchMeristemSizes.i[l][k]):
							.. (point (arctime m of branchMeristemSizes.i[l][k]) of branchMeristemSizes.i[l][k]) 
						endfor;
				branchMeristemFlippedSizes.i[l][k] := reverse(branchMeristemSizes.i[l][k] yscaled - 1);
				if branchMeristemOrientation.i[l] = -1:
					branchMeristemSizes.i[l][k] := reverse(branchMeristemSizes.i[l][k]);
					branchMeristemFlippedSizes.i[l][k] := reverse(branchMeristemFlippedSizes.i[l][k]);
				fi;
			endfor;
		fi;
	endfor;
	branchNSizes.i := k;
endfor;
endgroup;

picture branchElements[];
path branchPath[], branchOutline[], branchOutlineAndBranchItself[], meristemPath[];
pair branchOrigin[];
numeric branchOutlineLLx[], branchOutlineURx[], branchOutlineLLy[], branchOutlineURy[];
string branchType[], meristemType[], meristemOrder[];
numeric branchNumber, branchAngle[], branchScale[], branchLength[], meristemOrientation[], meristemParentBranch[], branchParent[], branchLocation[], branchParentMeristem[];
boolean branchActive[], branchFlipped[], meristemResized[], transverseLeafShading;

transverseLeafShading := false;

vardef ornament(expr seedPicture, ornScaleFactor, symMode, branchIterations, leafIterations, berryIterations) =
	save branchNumber, meristemNumber, symmetryMode;
	save ornamentScaleFactor;
	save mrResolution, olThickness, brsResolution, brMinSize, brMaxSize, meristemBuds;
	save seedPictureLLx, seedPictureLLy, seedPictureURx, seedPictureURy;
	
    ornamentScaleFactor := ornScaleFactor;
    
%   branchActualMaxSize.curlA := 0;
%	branchActualMaxSize.curlB := 0;
%	branchActualMaxSize.leafA := 0;
%	branchActualMaxSize.leafB := 0;
%	branchActualMaxSize.berryA := 0;
%   branchActualMinSize.curlA := infinity;
%	branchActualMinSize.curlB := infinity;
%	branchActualMinSize.leafA := infinity;
%	branchActualMinSize.leafB := infinity;
%	branchActualMinSize.berryA := infinity;
    
	mrResolution := meristemResolution * ornamentScaleFactor;
	olThickness := outlineThickness * ornamentScaleFactor;
	brsResolution := branchSizeResolution * ornamentScaleFactor;

    forsuffixes i := scantokens(liveBranchTypesList):
        brMaxSize.i := branchMaxSize.i * ornamentScaleFactor;
        brMinSize.i := branchMinSize.i * ornamentScaleFactor;
    endfor;

	forsuffixes i := scantokens(liveBranchTypesList):
		path meristemBuds.i[];
	endfor;
	
	forsuffixes i := scantokens(templatedBranchTypesList):
		path brTemplateSizes.i[], brTemplateFlippedSizes.i[], brMeristemSizes.i[][], brMeristemFlippedSizes.i[][];
		for j := 1 upto branchNSizes.i:
			brTemplateSizes.i[j] := branchTemplateSizes.i[j] if (ornamentScaleFactor <> 1): scaled ornamentScaleFactor fi; 
			brTemplateFlippedSizes.i[j] := branchTemplateFlippedSizes.i[j] if (ornamentScaleFactor <> 1): scaled ornamentScaleFactor fi;
			for k := 0 upto branchMeristemCount.i - 1:
				brMeristemSizes.i[k][j] := branchMeristemSizes.i[k][j] if (ornamentScaleFactor <> 1): scaled ornamentScaleFactor fi; 
				brMeristemFlippedSizes.i[k][j] := branchMeristemFlippedSizes.i[k][j] if (ornamentScaleFactor <> 1): scaled ornamentScaleFactor fi;
			endfor;
		endfor;
	endfor;

    branchNumber := -1;
    meristemNumber := -1;
    symmetryMode := symMode;

    pictureToBranches(seedPicture);

    seedPictureLLx := xpart(llcorner(seedPicture));
    seedPictureLLy := ypart(llcorner(seedPicture));
    seedPictureURx := xpart(urcorner(seedPicture));
    seedPictureURy := ypart(urcorner(seedPicture));
    
    if meristemNumber = -1:
		errmessage ("Provide at least one active branch for the ornament");
    fi;

    for j := 1 upto branchIterations:
        for i = scantokens shuffleNumbers(meristemNumber):
            if(uniformdeviate(2) > 1):
                positionBranch.curlA(i);
            else:
                positionBranch.curlB(i);
            fi;
        endfor;
    endfor;

    for j := 1 upto leafIterations:
        for i = scantokens shuffleNumbers(meristemNumber):
			if(meristemType[i] <> "generic"):
				if(uniformdeviate(2) > 1):
					positionBranch.leafA(i);
				else:
					positionBranch.leafB(i);
				fi;
			fi;
        endfor;
    endfor;

    for j := 1 upto berryIterations:
        for i = scantokens shuffleNumbers(meristemNumber):
			if(meristemType[i] <> "generic"):
				positionBranch.berryA(i);
			fi;
        endfor;
    endfor;
    
    save fillsImage, smallestBranchNumber;
    picture fillsImage;
    numeric smallestBranchNumber;
    smallestBranchNumber := 0;
    fillsImage := image();
                
    image(
        for particularPath within seedPicture:
            if filled particularPath:
                if (redpart(colorpart particularPath) = 1):
                    addto fillsImage also image (fill pathpart particularPath);
                else:
					fillsImage := fillsImage maskedWith reverse(pathpart particularPath);
                fi;
            fi;
        endfor;
        draw fillsImage;
        
        if symmetryMode = 2:
			smallestBranchNumber := -branchNumber;
        fi;
        
        for i := smallestBranchNumber upto branchNumber:
			if known branchActive[i]:
				if branchActive[i]:
					draw branchPic(i);
				fi;
			fi;
        endfor;
        )
enddef;
